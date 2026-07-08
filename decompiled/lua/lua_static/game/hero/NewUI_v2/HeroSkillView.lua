-- 【英雄技能界面：官职技能和主动技能分页签显示】

local HeroSkillView = class("HeroSkillView", function (  )
	return PopupBaseView:call("create")
end)

-- 转悠技能的cell
local HeroSkillBaseCell = class("HeroSkillBaseCell", function (  )
	return cc.TableViewCell:create()
end)

------------------------------------------ HeroSkillLayerCell Start --------------------------------------------
local HeroSkillLayerCell = class("HeroSkillLayerCell", function()
    return cc.Layer:create()
end)
local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
local NewHeroSkillLayer_Cell_Height = 140
local NewHeroSkillLayer_Cell_Width = 640

sprBtnState = 
{
    sprGreen = 1,
	sprYellow = 2, 
	sprGray = 3, 
}
-- isInBase：是否在官职技能中
function HeroSkillLayerCell:create(itemId,infoList,heroId, isInBase, isObtain)
    local ret = HeroSkillLayerCell.new()
    if ret:init(itemId,infoList,heroId, isInBase, isObtain) == false then
    	return nil
    end
    return ret
end

function HeroSkillLayerCell:init(itemId,infoList,heroId, isInBase, isObtain)
	--初始化界面
	MyPrint("HeroSkillLayerCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = "ccbi/HeroSkillLayerCell_v2.ccbi"

	CCLoadSprite:call("loadDynamicResourceByName", "goods")
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroSkillLayerCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
  	self:addChild(nodeccb)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self.ccbNode = nodeccb
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)

	MyPrint("HeroSkillLayerCell m_itemId is "..itemId)
	self.m_itemId = itemId
	self.m_infoList = infoList
	self.heroId = heroId
	self:setData(isInBase, isObtain)

	return true
end

function HeroSkillLayerCell:onTouchBegan(x, y)
	if self.father.page ~= 2 then
		return false
	end
	if isTouchInside(self.spr_green,x,y) and self.spr_green:isVisible() and isTouchInside(self.m_infoList,x,y) then
		self:onBtnUseClick()
		return true
	elseif isTouchInside(self.spr_yellow,x,y) and self.spr_yellow:isVisible() and isTouchInside(self.m_infoList,x,y) then
		self:onBtnViewClick()
		return true
	elseif isTouchInside(self.spr_gray,x,y) and self.spr_gray:isVisible() and isTouchInside(self.m_infoList,x,y) then
		return true
	end
	return false
end

function HeroSkillLayerCell:onTouchMoved(x, y)
end

function HeroSkillLayerCell:onTouchEnded(x, y)
end

function HeroSkillLayerCell:setSprBtnState(state )
	if state == sprBtnState.sprGreen then--green
		self.spr_green:setVisible(true)
		self.spr_yellow:setVisible(false)
		self.spr_gray:setVisible(false)
	elseif state == sprBtnState.sprYellow then--yellow
		self.spr_green:setVisible(false)
		self.spr_yellow:setVisible(true)
		self.spr_gray:setVisible(false)
	elseif state == sprBtnState.sprGray then--gray
		self.spr_green:setVisible(false)
		self.spr_yellow:setVisible(false)
		self.spr_gray:setVisible(true)
	elseif state == sprBtnState.none then
		self.spr_green:setVisible(false)
		self.spr_yellow:setVisible(false)
		self.spr_gray:setVisible(false)
	end
end
function HeroSkillLayerCell:setData(isInBase, isObtain)
	MyPrint("HeroSkillLayerCell setData start")

	local activeSkillInfo = HeroManager.getActiveSkillInfoById(self.m_itemId)
	if activeSkillInfo == nil then
		return
	end

	self.obtain = false
	local skillTable = HeroManager.getHeroSkillInfo()
	local skillInfo = {}

	if skillTable ~= nil then
		if skillTable[self.m_itemId] ~= nil then
			-- dump(skillTable[self.m_itemId], "HeroSkillLayerCell skill with itemId "..self.m_itemId)
			skillInfo = skillTable[self.m_itemId]
			self.obtain = true
			self.heroId = skillInfo.ownerId
		elseif isInBase then
			self.obtain = isObtain
		else
			MyPrint("HeroSkillLayerCell skill with itemId is nil")
		end
	else
		MyPrint("HeroSkillLayerCell getHeroSkillInfo is nil")
	end
	MyPrint("HeroSkillLayerCell self.obtain is "..tostring(self.obtain))

	local skillName = CCCommonUtilsForLua:call("getNameById", tostring(self.m_itemId))
	if not skillName or skillName == "" then
		return
	end
	local skillLearnLv = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "learn_lv")
	MyPrint(" self.m_itemId skillLearnLv >>>> ", self.m_itemId, skillLearnLv)
	local hyperText = "<s 18><c d5be7fff>"..skillName
	if skillLearnLv and skillLearnLv ~= "" then
		local heroInfo = HeroManager.getHeroInfo()
		local info = heroInfo[self.heroId]
		local heroLevel = 0
		if info and info.level then
			heroLevel = tonumber(info.level)
		end		
		if not self.obtain then
			if tonumber(heroLevel) >= tonumber(skillLearnLv) then
				hyperText = hyperText.." <c 00ff00ff>"..getLang("169770")
			else
				hyperText = hyperText.." <c ff0000ff>"..getLang("169771",skillLearnLv)
			end
		end
	end
	local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(300,0),false,false)
    dateLabel:setAnchorPoint(cc.p(0,0.5))
	self.m_nameLabel:setString("")
	self.node_cellTitle:removeAllChildren()
	self.node_cellTitle:addChild(dateLabel)

	self.m_desLabel:setString(activeSkillInfo:getDesStr())

	self.m_picNode:removeAllChildren()
	local spriteName = CCCommonUtilsForLua:call("getIcon", self.m_itemId)
	MyPrint("HeroSkillLayerCell skill pic is "..spriteName)
	local spr = CCLoadSprite:createSprite(spriteName)
	self.m_picNode:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
	CCCommonUtilsForLua:call("setSpriteGray", spr, not(self.obtain))
	self.m_timeNode:setVisible(false)
	self:setSprBtnState(sprBtnState.sprGray)

	--计时
	local now = LuaController:call("getTimeStamp")
	MyPrint("HeroSkillLayerCell now time is "..tostring(now))
	local endTime = 0
	local actTime = 0
	local state = 0
	if self.obtain then
		-- dump(skillInfo, "HeroSkillLayerCell skillInfo is ")
		if skillInfo.endTime ~= nil then
			endTime = tonumber(skillInfo.endTime)
		end
		if skillInfo.actTime ~= nil then
			actTime = tonumber(skillInfo.actTime)
		end
		if skillInfo.state ~= nil then
			state = tonumber(skillInfo.state)
		end
	end

	local activeSkillInfo = HeroManager.getActiveSkillInfoById(self.m_itemId)
	if activeSkillInfo and activeSkillInfo.isActive and activeSkillInfo:isActive() == false then
		actTime = 0
	end
	
	local function onEnterFrame( dt )
		self.m_btnUse:setVisible(false)
		self.m_btnView:setVisible(false)
		now = LuaController:call("getTimeStamp")
		if actTime > now and state ~= 0 then--激活状态 actTime大于当前时间 同时状态不等于0 状态等于0为未使用状态
			MyPrint("actTime > now")
			local left = actTime - now
			MyPrint("HeroSkillCell onEnterFrame left time is "..left)
			left = math.max(left, 0)
			-- self.m_btnUse:setVisible(true)
			-- self.m_btnUse:setEnabled(false)
			self:setSprBtnState(sprBtnState.sprGray)
			-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnUse, "")
			self.txt_btnLabel:setString("")
			local tmp = getLang("169629")
			tmp = tmp.."\n"..format_time(left)
			self.m_timeTxt:setString(tmp)
		elseif endTime > now and state ~= 0 then--冷却状态 endTime大于当前时间 同时状态不等于0 状态等于0为未使用状态
			MyPrint("endTime > now")
			local left = endTime - now
			MyPrint("HeroSkillCell onEnterFrame left time is "..left)
			left = math.max(left, 0)
			-- self.m_btnUse:setVisible(true)
			-- self.m_btnUse:setEnabled(false)
			self:setSprBtnState(sprBtnState.sprGray)
			-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnUse, "")			
			self.txt_btnLabel:setString("")
			local tmp = getLang("169630")
			tmp = tmp.."\n"..format_time(left)
			self.m_timeTxt:setString(tmp)
			self.m_parNode:removeAllChildren()
		else
			self.m_timeNode:setVisible(false)
			if self.obtain then
				-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnUse, getLang("169631"))
				self.txt_btnLabel:setString(getLang("169631"))
				-- self.m_btnUse:setEnabled(true)
				self.m_btnUse:setVisible(true)
				self:setSprBtnState(sprBtnState.sprGreen)
			elseif isInBase==false then
				-- self.m_btnView:setVisible(true)
				-- self.m_btnView:setEnabled(true)
				self:setSprBtnState(sprBtnState.sprYellow)
				-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnView, getLang("115018"))
				self.txt_btnLabel:setString(getLang("115018"))
			else
				self:setSprBtnState(sprBtnState.none)
			end
			if self.entry ~= nil then
				local scheduler = cc.Director:getInstance():getScheduler()
				scheduler:unscheduleScriptEntry(self.entry)
			end
			self.m_parNode:removeAllChildren()
		end
	end
	
	self.m_parNode:removeAllChildren()
	MyPrint("HeroSkillCell skill endTime is ",endTime)
	self.m_btnUse:setVisible(false)
	self.m_btnView:setVisible(false)
	if actTime > now and state ~= 0 then
		-- self.m_btnUse:setEnabled(false)
		-- self.m_btnUse:setVisible(true)
		self:setSprBtnState(sprBtnState.sprGray)
		self.m_timeNode:setVisible(true)
		onEnterFrame(0)
		local scheduler = cc.Director:getInstance():getScheduler()
		if self.entry ~= nil then
			scheduler:unscheduleScriptEntry(self.entry)
		end
		self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
		for i=0,1 do
			local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/HeroSkill_"..i)
            if nil ~= particle then
                self.m_parNode:addChild(particle)
            end
        end
	elseif endTime > now and state ~= 0 then
		-- self.m_btnUse:setEnabled(false)
		-- self.m_btnUse:setVisible(true)
		self:setSprBtnState(sprBtnState.sprGray)
		self.m_timeNode:setVisible(true)
		onEnterFrame(0)
		local scheduler = cc.Director:getInstance():getScheduler()
		if self.entry ~= nil then
			scheduler:unscheduleScriptEntry(self.entry)
		end
		self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
	else
		if self.obtain then
			-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnUse, getLang("169631"))
			self.txt_btnLabel:setString(getLang("169631"))
			self.m_btnUse:setVisible(true)
			-- self.m_btnUse:setEnabled(true)
			self:setSprBtnState(sprBtnState.sprGreen)
		elseif isInBase==false then
			-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnView, getLang("115018"))
			self.txt_btnLabel:setString(getLang("115018"))
			-- self.m_btnView:setVisible(true)
			-- self.m_btnView:setEnabled(true)
			self:setSprBtnState(sprBtnState.sprYellow)
		else
			self:setSprBtnState(sprBtnState.none)
		end
		self.m_timeNode:setVisible(false)
	end
end

function HeroSkillLayerCell:onBtnUseClick()	
    -- Dprint("HeroSkillLayerCell:onBtnUseClick self.heroId is ", self.heroId, self.m_itemId)
	if self.father.page ~= 2 then
		return
	end
	local heroInfo = HeroManager.getHeroInfo()
	local info = heroInfo[self.heroId]
	if info ~= nil then
		if info.state == HeroState.Captured or info.state == HeroState.Dead then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("169734"))
			return
		end

		HeroManager.useSkill(tonumber(self.heroId), self.m_itemId)
	end
end

function HeroSkillLayerCell:onBtnViewClick()
	if self.father.page ~= 2 then
		return
	end
    -- Dprint("HeroSkillLayerCell:onBtnViewClick self.heroId is ", self.heroId, self.m_itemId)
    local heroId = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "general")

    local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local view = Drequire(luaPath):create(heroId,tostring(self.m_itemId))
    PopupViewController:addPopupInView(view)
end

function HeroSkillLayerCell:onEnter()
end

function HeroSkillLayerCell:onExit()
	if self.entry ~= nil then
		local scheduler = cc.Director:getInstance():getScheduler()
		scheduler:unscheduleScriptEntry(self.entry)
	end
end

------------------------------------------ HeroSkillLayerCell End --------------------------------------------
function HeroSkillView:ctor( heroId, page )
	self.heroId = heroId
	self.page = page or 1
	-- 主动技能
	self.m_data = {}
	-- 专有技能
	self.m_baseData = {}
end

function HeroSkillView.create(heroId, page)
	local ret = HeroSkillView.new(heroId, page)
	Drequire("game.hero.NewUI_v2.HeroSkillView_ui"):create(ret, 0)
	if ret:initView() ~= true then
		ret = nil
	end
	return ret
end

function HeroSkillView:initView(  )
	MyPrint("HeroSkillView:initView")

    -- [Awen]改成全局变量，不用每次都重新获取
    self.m_heroInfo = HeroManager.getHeroInfoById(self.heroId)
    if nil == self.m_heroInfo then
    	return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_infoList:getContentSize())
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_infoList:addChild(scrollView)
    self.scrollView = scrollView
    if HeroStarSkillTreeCtl:isOpen(self.heroId) then
		self.startSkillTree = Drequire("game.hero.NewUI_v2.HeroStarSkillTreeNode"):
		create(self.ui.m_infoList:getContentSize(),self.heroId)
		self.ui.m_infoList:addChild(self.startSkillTree)
	else
        self.m_tableView2 = cc.TableView:create(cc.size(self.ui.m_infoList:getContentSize().width, self.ui.m_infoList:getContentSize().height - self.ui.m_tabDesc:getContentSize().height))
		self.m_tableView2:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView2:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView2:setDelegate()
		self.m_tableView2:setAnchorPoint(cc.p(0, 0))
		self.m_tableView2:setSwallowsTouches(true)
		self.ui.m_infoList:addChild(self.m_tableView2)

		local function cellSizeForTableBottom( view, idx )
			return self:cellSizeForTableBottom(view, idx)
		end

		local function tableCellAtIndexBottom( view, idx )
			return self:tableCellAtIndexBottom(view, idx)
		end

		local function numberOfCellsInTableViewBottom( view )
			return self:numberOfCellsInTableViewBottom(view)
		end

		self.m_tableView2:registerScriptHandler(cellSizeForTableBottom,cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView2:registerScriptHandler(tableCellAtIndexBottom,cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView2:registerScriptHandler(numberOfCellsInTableViewBottom,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

	end
   

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
	
	-- 专有技能
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_initiativeButton, getLang("169739"))
	-- 主动技能
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_proprietaryButton, getLang("118000"))

	
	self.ui.m_tabDesc:setString(getLang('169887'))	--169887=非战斗类的官职技能必须将该英雄任命在有对应属性的官职上生效。
	return true
end
function HeroSkillView:jumpToStarTreeNode(skillId)
	if self.startSkillTree then
		self.startSkillTree:jumpToSkillIdNode(skillId)
	end
end
function HeroSkillView:cellSizeForTableBottom( view, idx )
	-- body
	return 640, 140
end

function HeroSkillView:tableCellAtIndexBottom( view, idx )
	-- body

	idx = idx+1
    if idx > #self.m_baseData then
		return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then 
		cell:setData(self.m_baseData[idx])
    else
        cell = HeroSkillBaseCell.new(self.m_baseData[idx], self)
    end
    return cell
end

function HeroSkillView:numberOfCellsInTableViewBottom( view )
	-- body
	return #self.m_baseData
end

-- function HeroSkillView:onClickTalent()
-- 	local luaPath = "game.hero.HeroTalentView"
--     myRequire(luaPath)
--     local herotalent = HeroTalentView:create(self.heroId,"")
--     PopupViewController:addPopupInView(herotalent)
-- end

function HeroSkillView:onEnter(  )
	-- body
	self:call("setTitleName", getLang("102539"))
	self:call("showCloseBtn", true)
    self.ui.m_tabDesc:setVisible(true)
	self.ui.m_pNodeDes:setVisible(true)
	-- [Awen]判断属性中是否包含skill_show，0：专有技能+ 主动技能	1：专有技能	2：主动技能	3：什么都没有直接进天赋
    if self.m_heroInfo.skill_show ~= nil then
		local initiativeButtonPosX = self.ui.m_initiativeButton:getPositionX()
		local proprietaryButtonPosX = self.ui.m_proprietaryButton:getPositionX()
		--local midPosX = (initiativeButtonPosX + proprietaryButtonPosX) / 2
		local midPosX = 0
    	if self.m_heroInfo.skill_show == "1" then
    		self.page = 1
    		self.ui.m_initiativeButton:setPositionX(midPosX)
    		self.ui.m_initiativeButton:setPreferredSize(cc.size(620,60))
    		self.ui.m_proprietaryButton:setVisible(false)
    		self.ui.m_btnLineSprite:setVisible(false)
    	elseif self.m_heroInfo.skill_show == "2" then
    		self.page = 2
    		self.ui.m_initiativeButton:setVisible(false)
    		self.ui.m_proprietaryButton:setPositionX(midPosX)
    		self.ui.m_proprietaryButton:setPreferredSize(cc.size(620,60))
    		self.ui.m_btnLineSprite:setVisible(false)
    		self.ui.m_tabDesc:setVisible(false)
			self.ui.m_pNodeDes:setVisible(false)
    	end
    end	

	self:generateData()
	self:refreshView()

	local function onRefresh( ref )
		self:generateData()
		self:refreshView()
	end
	local handler = self:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
end

function HeroSkillView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
	self:call("showCloseBtn", false)
end

function HeroSkillView:onInitiativeButtonClick(  )
	MyPrint("HeroSkillView:onInitiativeButtonClick")
	-- body
	self.page = 1
	self:generateData()
	self:refreshView()
	self.ui.m_tabDesc:setVisible(true)
	self.ui.m_pNodeDes:setVisible(true)
end

function HeroSkillView:onProprietaryButtonClick(  )
	MyPrint("HeroSkillView:onProprietaryButtonClick")
	-- body
	self.page = 2
	self:generateData()
	self:refreshView()
	self.ui.m_tabDesc:setVisible(false)
	self.ui.m_pNodeDes:setVisible(false)
end

function HeroSkillView:generateData(  )
	-- body
	MyPrint("HeroSkillView:generateData")
	self.m_data = {}
	self.m_baseData = {}

	-- 专有技能
	self.m_baseData = self.m_heroInfo:getAllBaseSkillInfo()
	-- dump(self.m_baseData, "self.m_baseData")

	-- 主动技能
	self:sortData()
end

function HeroSkillView:refreshView(  )
	-- body
	MyPrint("HeroSkillView:refreshView")
	self.scrollView:getContainer():removeAllChildren()
	if self.startSkillTree then
		self.startSkillTree:setVisible(false)
		self.ui.m_sprBg:setVisible(false)
	end
	if self.m_tableView2 then
		self.m_tableView2:setVisible(false)
	end
	self.scrollView:setVisible(false)
    if self.page == 1 then
		-- 专有技能页
		self.ui.m_initiativeButton:setEnabled(false)
		self.ui.m_proprietaryButton:setEnabled(true)
        if  self.startSkillTree then
           self.startSkillTree:setVisible(true)
		   self.startSkillTree:refreshTree()
		   self.ui.m_sprBg:setVisible(true)
		elseif  self.m_tableView2 then
		   self.m_tableView2:setVisible(true)
		   self.m_tableView2:reloadData()
		   self.m_tableView2:setContentOffset(cc.p(0, self.ui.m_infoList:getContentSize().height - self.m_tableView2:getContentSize().height))
		end
	else
		self.ui.m_initiativeButton:setEnabled(true)
		self.ui.m_proprietaryButton:setEnabled(false)

		-- 主动技能
		self.scrollView:setVisible(true)

		self.scrollView:getContainer():removeAllChildren()
		local cH = self.ui.m_infoList:getContentSize().height
	    local height = 0
	    local mainNode = cc.Node:create()
	    self.m_baseScale = 1
	    for i,v in ipairs(self.m_data) do
	    	local cell = nil
	    	-- [awen] 如果该技能在官职技能里，并且未获取或等级非最大级，则按升星处理
	    	local isInBase = false
	    	local isObtain = false
	    	for k,vv in pairs(self.m_baseData) do
	    		if vv.id == v.skillId then
	    			isInBase = true
	    			isObtain = self.m_baseData[k]:isObtain() and self.m_heroInfo.obtain
	    			-- Dprint('HeroSkillView:refreshView aaaaa',isObtain,self.m_baseData[k]:getLevel(),self.m_baseData[k]:getMaxLevel())
	    			if isObtain == false or self.m_baseData[k]:getLevel() <  self.m_baseData[k]:getMaxLevel() then
		    			cell = HeroSkillBaseCell.new(self.m_baseData[k], self)
		    		end
	    			break
	    		end
	    	end
	    	if not cell then
	    		-- Dprint('HeroSkillView:refreshView bbbbb')
		    	cell = HeroSkillLayerCell:create(v.skillId,self.ui.m_infoList,self.heroId, isInBase, isObtain)
		    end

	    	mainNode:addChild(cell)
	    	cell.father = self
	    	height = height + NewHeroSkillLayer_Cell_Height * self.m_baseScale
	    	cell:setPosition(cc.p(0, 0 - height))
	    	cell:setScale(self.m_baseScale)
	    end

	    self.scrollView:addChild(mainNode)
	    mainNode:setPosition(cc.p(0, height))
	    self.scrollView:setContentSize(CCSize(self.ui.m_infoList:getContentSize().width,height))
	    self.scrollView:setContentOffset(CCPoint(0, cH - height))

	end
end



function HeroSkillView:sortData()
	MyPrint("HeroSkillView:sortData")
	local data = CCCommonUtilsForLua:getGroupByKey("general_skill")
	local skillTable = HeroManager.getHeroSkillInfo()
	self.m_data = {}

	-- 判断英雄最大等级以及技能可学习等级来进行判断
	local heroMaxLevel = tonumber(self.m_heroInfo.max_level)
	-- local heroMaxLevel = heroInfo:getNextBreach()
	MyPrint("heroMaxLevel ", heroMaxLevel)
	local tmp_data = {}
	for k,v in pairs(data) do
		local skillType = 0
    	if v.type ~= nil then
    		skillType = tonumber(v.type)
    	end
    	if skillType ~= 0 and skillType ~= 2 and v.general == self.heroId then
	    	local obtain = 0
			if skillTable ~= nil and skillTable[k] ~= nil then
				obtain = 1
			end
			local learn_lv = math.tonumber(v.learn_lv or 0)
			MyPrint("skillId ", v.id, " learn_lv ", learn_lv)
			if learn_lv <= heroMaxLevel then
				tmp_data[k] = {skillId = k, obtain = obtain}
			end
    	end
  	end
  	dump(tmp_data, "tmp_data")
  	-- 筛选高级技能逻辑
  	for skillId, skillData in pairs(tmp_data) do
  		local tmp = data[skillId]
		  local delete_high_data = {}
  		if tmp.replace then
  			local tbl = string.split(tmp.replace, ";")
  			for i, key in pairs(tbl) do
  				if tmp_data[key] then
  					if tmp_data[key].obtain == 1 then
  						-- 如果高级技能存在，且已经学会,丢弃自己
  						tmp_data[skillId] = nil
  						break
  					else
  						-- 如果高级技能没学会，则丢弃高级技能
						delete_high_data[key] = clone(tmp_data[key])
  						tmp_data[key] = nil
  					end
  				end
  			end
  		end

		-- 传承开启且完成传承，用传承技能变成被动技能，删除主动技能
	    if CCCommonUtilsForLua:isFunOpenByKey("hero_talent_skill_inheritance") then 
	    	if tmp then 
				local newSkillId = HeroManager.getInheritSkillId(tmp.general, skillId)
				if skillId ~= newSkillId then 
					tmp_data[skillId] = nil

					-- 没有传承技能的高级技能显示一个出来
					for k_h, v_h in pairs(delete_high_data) do
						local new_high_id = HeroManager.getInheritSkillId(tmp.general, k_h)
						if new_high_id == k_h then
							tmp_data[k_h] = v_h
							break
						end
					end
				end
			end
	    end 
  	end
  		
  	-- 重新组织顺序逻辑
  	for skillId, skillData in pairs(tmp_data) do
  		self.m_data[#self.m_data + 1] = skillData
  	end

  	function sortByObtain(a, b)
  		-- [awen]如果a，b都在官职技能里，则按id大小排序
  		local hasA = false
  		local hasB = false
  		for k,v in pairs(self.m_baseData) do
  			if v.id == a.skillId then
  				hasA = true
  			end
  			if v.id == b.skillId then
  				hasB = true
  			end
  		end
  		if hasA and hasB then
  			return a.skillId < b.skillId
  		end

		return a.obtain > b.obtain
	end
	table.sort(self.m_data, sortByObtain)
	dump(self.m_data, "NewHeroSkillLayer:sortData")
end

-- --------------------------------------------------

function HeroSkillBaseCell:ctor( skillInfo, father )
	-- body
	self.skillInfo = skillInfo
	self.father = father

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HeroSkillLayerCell_New_v2.ccbi"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        return false
    end

    self:addChild(node)

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self:setData(self.skillInfo)
end


function HeroSkillBaseCell:setData( skillInfo )


-- 	标记说明:
--  <c FFFFFFFF>颜色-从当前定义开始生效，直到遇到下个颜色标记 RGBA次序 16进制颜色格式,支持半透明
--  <s 字体大小数字>字体大小-从当前定义开始生效一直到遇到下个定义服
--  <h 超链接文本@自定义超链接参数数据>
--  <n>代码中的硬回车换行符,如果在文本文件中编辑不需要，直接回车换行就可以
--  <$ id>参数替代字符 需与程序约定id的意义 比如name代表玩家真实名称等。。。
--  <p 图片名称>
 
--  颜色默认白色
--  字体大小默认12号
 
--  样本:
-- 这是一个12号字,<s 13>欢迎<c 00ff00ff><$ name><c ffffffff>来到游戏。<c ff000088>颜<c ffff0088>色<c ff00ff88>透明<p icon29x29.png>COKICON<c 0000ffff><h 超链接@stringParamTest><c ffffffff>恢复颜色,强制换行<n><s 25>25号字大不大?大不大<s 14>不大真不大
--  */


-- /**
--  map<string , string > escMap;
--  escMap["name"]="张三哥";
--  IFHyperlinkText* pUI= IFHyperlinkText::create("<s 12>这是一个普通文本,欢迎<c 00ff00ff><$ name><c ffffffff>来到游戏。<c ff000088>红颜色半透明来了<c 0000ffff><h 超链接@stringParamTest><c ffffffff>恢复颜色<n>强制换个行<s 25>25号字<p icon29x29.png>大不大?大不大<s 14>不大真不大", Size(300,200),escMap);
	-- body
	self.m_nextDesLabel:setString("")
	self.m_nextNumLabel:setString("")
	self.m_unlockLabel:setString("")
	self.m_btnLabel:setString("")
	self.m_upNode:setVisible(false)
	self.m_btnUpLevel:setVisible(false)
	self.m_btnUpStar:setVisible(false)
	self.m_btnUpLevel:setEnabled(true)
	self.m_btnUpStar:setEnabled(true)
	self.m_nowNode:removeAllChildren()
	self.m_nextNode:removeAllChildren()
	-- 169836    升级
	self.m_upTxt:setString(getLang("169836"))
	self.skillInfo = skillInfo
	local heroInfo = skillInfo:getHeroInfo()
	-- dump(heroInfo, "hero skill cell info+++")
	if nil == heroInfo then
		return
	end

	self.m_picNode:removeAllChildren()
	local picstr = skillInfo:getIconStr()
	MyPrint("skillInfo .id ", skillInfo.id)
	MyPrint("picstr .... ", picstr)
	local spr = CCLoadSprite:call("createSprite", picstr)
	self.m_picNode:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
	-- 105455=当前等级
	
	self.m_nowDesLabel:setString(getLang("105455") .. " " .. skillInfo:getPreDescription())

	if skillInfo:isObtain() == false then
		CCCommonUtilsForLua:call("setSpriteGray", spr, true)
		local star = skillInfo:getObtainStarOfHero()
		-- 169844    {0}星解锁
		self.m_unlockLabel:setString(getLang("169844", tostring(star)))
		self.m_nowNumLabel:setString(skillInfo:getAddDescriptionByLevel(1))
		self.m_lvLabel:setString("1")

		if skillInfo:getObtainStarOfHero() == heroInfo:getCurStar() + 1 then
			if skillInfo:getHeroInfo():isObtain() then
				-- 显示升星按钮
				self.m_btnUpStar:setVisible(true)
				-- 169833    升星
				self.m_btnLabel:setString(getLang("169833"))
			end
		else
			-- 什么都不显示
		end
	else
		self.m_nowNumLabel:setString(skillInfo:getAddDescriptionByLevel(skillInfo:getLevel()))
		if skillInfo:getLevel() <  skillInfo:getMaxLevel() then
			-- 105456=下一等级
			-- self.m_nextDesLabel:setString(getLang("105456") .. " " .. skillInfo:getPreDescription())
			-- self.m_nextNumLabel:setString(skillInfo:getAddDescriptionByLevel(skillInfo:getLevel() + 1))
			
			if skillInfo:getHeroInfo():isObtain() then
				-- 显示升级按钮
				self.m_btnUpLevel:setVisible(true)
				self.m_btnLabel:setString(getLang("169836"))
				-- self.m_upNode:setVisible(true)
			end
		else
			-- 169843    已达最大等级
			self.m_unlockLabel:setString(getLang("169843"))
			-- 不显示按钮
		end
		self.m_lvLabel:setString(tostring(skillInfo:getLevel()))
	end
	if heroInfo.obtain and heroInfo.state == HeroState.Dead or heroInfo.state == HeroState.Captured then
		CCCommonUtilsForLua:call("setSpriteGray", spr, true)
	end
	self.m_nowNumLabel:setPositionX(self.m_nowDesLabel:getPositionX() + self.m_nowDesLabel:getContentSize().width)
	-- self.m_nextNumLabel:setPositionX(self.m_nextDesLabel:getPositionX() + self.m_nextDesLabel:getContentSize().width)
	
	-- local width1 = self.m_nowDesLabel:getContentSize().width + self.m_nowNumLabel:getContentSize().width
	-- local lwidth1 = 0

	local nowLabel1 = self.m_nowDesLabel:getString()
	local nowLabel2 = self.m_nowNumLabel:getString()
	local curLevel = skillInfo:getValueByLevel(skillInfo:getLevel())
	if nowLabel1 ~= "" and nowLabel2 ~= "" then
		if self.m_nowDesLabel:getContentSize().width < 295 and self.m_nowDesLabel:getContentSize().width + self.m_nowNumLabel:getContentSize().width > 300 then
			nowLabel1 = nowLabel1 .. "\n"
		end

		nowLabel2 = self:processLevelLabel(curLevel, nowLabel2)
		-- +持续时间
		local ret = ''
		local lastTime = CCCommonUtilsForLua:call("getPropById", skillInfo.id, "description1_duration")
		if lastTime ~= "" then
			ret = ret .. getLang("5502544", lastTime)
		end

		-- 5502545    ,冷却时间{0}小时
		local cd_time = self:getCDTime(skillInfo.id, heroInfo)
		cd_time = cd_time / (60 * 60)
		local roundcdtime = math.floor(cd_time)
		if roundcdtime - cd_time == 0 then
			cd_time = tostring(cd_time)
		else
			cd_time = string.format("%.1f", cd_time)
		end
		if tonumber(cd_time) > 0 then
			ret = ret .. getLang("5502545", cd_time)
		end


		local str1 = nil
		local pos = string.find(nowLabel1, '{0}')
		if pos then
			-- MyPrint("str1 ~~~~~~", nowLabel1)
			str1 = "<s 15><c 996633ff>" .. string.sub(nowLabel1, 1, pos-1) .. "<c 00ff00ff>" .. nowLabel2 .. "<c 996633ff>"
			local length = string.len(nowLabel1)
			if pos+3 < length then
				str1 = str1 .. string.sub(nowLabel1, pos+3, length) .. ret
			else
				str1 = str1 .. ret
			end
		else
			str1 = "<s 15><c 996633ff>" .. nowLabel1 .. "<c 00ff00ff>" .. nowLabel2 .. "<c 996633ff>" .. ret
		end

		-- MyPrint("str1 ", str1)
		local label1 = IFHyperlinkText:call("create", str1, cc.size(300,0))
		label1:setAnchorPoint(cc.p(0, 0.5))
		self.m_nowNode:addChild(label1)
	end

	-- local nextLabel1 = self.m_nextDesLabel:getString() 
	-- local nextLabel2 = self.m_nextNumLabel:getString()
	-- if nextLabel1 ~= "" and nextLabel2 ~= "" then
	-- 	if self.m_nextDesLabel:getContentSize().width < 311 and self.m_nextDesLabel:getContentSize().width + self.m_nextNumLabel:getContentSize().width > 316 then
	-- 		nextLabel1 = nextLabel1 .. "\n"
	-- 	end
		
	-- 	nextLabel2 = self:processLevelLabel(curLevel, nextLabel2)
	-- 	local str2 = utils.getLinkTextStr( nextLabel1, nextLabel2, 15, '939393ff', '84E9AAff' )
	-- 	if not str2 then
	-- 		local tabContent = {"<s 15><c 939393ff>" , nextLabel1 , "<c 84E9AAff>" , nextLabel2}
	-- 		str2 = table.concat( tabContent, '' )
	-- 	end
	-- 	MyPrint("str2 ", str2)
	-- 	local label2 = IFHyperlinkText:call("create", str2, cc.size(316,0))
	-- 	label2:setAnchorPoint(cc.p(0, 1))
	-- 	self.m_nextNode:addChild(label2)
	-- end

	self.m_nowDesLabel:setString("")
	self.m_nowNumLabel:setString("")
	self.m_nextDesLabel:setString("")
	self.m_nextNumLabel:setString("")

	self.m_nameLabel:setString(skillInfo:getName())
end

function HeroSkillBaseCell:processLevelLabel( levelNum, oldLevelLabelTxt )
	-- dump("HeroSkillBaseCell:processLevelLabel+++ ".. levelNum ..", "..oldLevelLabelTxt)
	local newLevelTxt = oldLevelLabelTxt
	if levelNum == 0 then --level等于0，则视为无效数据，不显示相关信息
		newLevelTxt = ""
	end
	return newLevelTxt
end

function HeroSkillBaseCell:onEnter(  )
	-- body
	local function onGetSkillUpEnd( ref )
		if ref == nil then
			return
		end
		local id = ref:getCString()
		-- if id ~= self.skillInfo.id then
		-- 	return
		-- end
		self:setData(self.skillInfo)
	end
	local handler1 = self:registerHandler(onGetSkillUpEnd)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "hero_info_back_upskill")

end

function HeroSkillBaseCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_upskill")
	-- body
end

function HeroSkillBaseCell:onBtnUpLevelClick(  )
	Dprint('HeroSkillBaseCell:onBtnUpLevelClick', self.father.page)
	local view = myRequire("game.hero.HeroSkillUpgradeView"):create(self.skillInfo, self.father)
	PopupViewController:call("addPopupView", view)
end

function HeroSkillBaseCell:onBtnUpStarClick(  )
	Dprint('HeroSkillBaseCell:onBtnUpStarClick', self.father.page)
	-- if self.father.page ~= 1 then
	-- 	return
	-- end
	local view = myRequire("game.hero.NewUI.HeroStarUpView").create(self.skillInfo:getHeroId())
	PopupViewController:call("addPopupInView", view)
end


function HeroSkillBaseCell:getCDTime( skillId, heroInfo  )
	local cd_time = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cd_time"))
	-- MyPrint("str1 cd_time", cd_time)
	cd_time = cd_time * 60
	-- 增加作用号的作用
	local effId = math.tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "cdtime_effect"))
	-- MyPrint("str1 effId", effId)
	if effId == 0 then
		return cd_time
	end

	if nil == heroInfo then
		return cd_time
	end

	local value = heroInfo:getStaticEffValueOnEquipAndSuit(effId)
	cd_time = cd_time * (1 - value / 100)
	cd_time = math.max(cd_time, 0)
	cd_time = math.floor(cd_time)
	-- MyPrint("str1 cd_time2 ", cd_time)
	return cd_time
end


return HeroSkillView

