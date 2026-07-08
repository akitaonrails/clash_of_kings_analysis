-- 【英雄技能：官职技能和主动技能同时显示】

local HeroSkillLayer = class("HeroSkillLayer", function()
        return PopupBaseView:create()
    end
)
HeroSkillLayer.__index = HeroSkillLayer

local HeroManager = require("game.hero.HeroManager")

local HeroSkillLayer_Cell_Height = 125
local HeroSkillLayer_Cell_Width = 640

sprBtnState = 
{
    sprGreen = 1,
	sprYellow = 2, 
	sprGray = 3, 
}
------------------------------------------ HeroSkillLayerCell Start --------------------------------------------
local HeroSkillLayerCell = class("HeroSkillLayerCell", function()
    return cc.Layer:create()
end)

function HeroSkillLayerCell:create(itemId,infoList,heroId)
    local ret = HeroSkillLayerCell.new()
    if ret:init(itemId,infoList,heroId) == false then
    	return nil
    end
    return ret
end

function HeroSkillLayerCell:init(itemId,infoList,heroId)
	--初始化界面
	MyPrint("HeroSkillLayerCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroSkillLayerCell_v2.ccbi"

	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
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
	self:setData()

	return true
end

function HeroSkillLayerCell:onTouchBegan(x, y)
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
	end
end
function HeroSkillLayerCell:setData()
	MyPrint("HeroSkillLayerCell setData start")

	self.obtain = false
	local skillTable = HeroManager.getHeroSkillInfo()
	local skillInfo = {}

	if skillTable ~= nil then
		if skillTable[self.m_itemId] ~= nil then
			-- dump(skillTable[self.m_itemId], "HeroSkillLayerCell skill with itemId "..self.m_itemId)
			skillInfo = skillTable[self.m_itemId]
			self.obtain = true
			self.heroId = skillInfo.ownerId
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
	--[[local descNum = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "base")
	local descType = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "type_value"))
	if descType == 0 then
		descNum = descNum.."%"
	end
	local desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "description")
	self.m_desLabel:setString(getLang(desc,descNum))]]
	MyPrint("self.m_itemId = ", self.m_itemId)
	local activeSkillInfo = HeroManager.getActiveSkillInfoById(self.m_itemId)
	if activeSkillInfo == nil then
		return
	end
	self.m_desLabel:setString(activeSkillInfo:getDesStr())
	
	self.m_picNode:removeAllChildren()
	local spriteName = CCCommonUtilsForLua:call("getIcon", self.m_itemId)
	MyPrint("HeroSkillLayerCell skill pic is "..spriteName)
	local spr = CCLoadSprite:createSprite(spriteName)
	self.m_picNode:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
	CCCommonUtilsForLua:call("setSpriteGray", spr, not(self.obtain))
	-- self.m_btnUse:setEnabled(false)
	self.m_timeNode:setVisible(false)
	-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnUse, getLang("169631"))
	-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnView, getLang("115018"))
	-- self.m_btnView:setEnabled(false)
	self:setSprBtnState(sprBtnState.sprGray)
	if self.obtain then
		-- self.m_btnView:setVisible(false)
		-- self.m_btnUse:setVisible(true)
	else
		-- self.m_btnView:setVisible(true)
		-- self.m_btnUse:setVisible(false)			
	end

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

	
	local function onEnterFrame( dt )
		-- self.m_btnUse:setVisible(false)
		-- self.m_btnView:setVisible(false)
		now = LuaController:call("getTimeStamp")
		if actTime > now and state ~= 0 then--激活状态 actTime大于当前时间 同时状态不等于0 状态等于0为未使用状态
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
				-- self.m_btnUse:setVisible(true)
				self:setSprBtnState(sprBtnState.sprGreen)
			else
				-- self.m_btnView:setVisible(true)
				-- self.m_btnView:setEnabled(true)
				self:setSprBtnState(sprBtnState.sprYellow)
				-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnView, getLang("115018"))
				self.txt_btnLabel:setString(getLang("115018"))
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
	-- self.m_btnUse:setVisible(false)
	-- self.m_btnView:setVisible(false)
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
			-- self.m_btnUse:setVisible(true)
			-- self.m_btnUse:setEnabled(true)
			self:setSprBtnState(sprBtnState.sprGreen)
		else
			-- CCCommonUtilsForLua:call("setButtonTitle" , self.m_btnView, getLang("115018"))
			self.txt_btnLabel:setString(getLang("115018"))
			-- self.m_btnView:setVisible(true)
			-- self.m_btnView:setEnabled(true)
			self:setSprBtnState(sprBtnState.sprYellow)
		end
		self.m_timeNode:setVisible(false)
	end
end

function HeroSkillLayerCell:onBtnUseClick()	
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
	local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local heroId = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "general")
    local herotalent = Drequire(luaPath):create(heroId, tostring(self.m_itemId))
    PopupViewController:call("addPopupInView", herotalent)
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

------------------------------------------ HeroSkillLayer Start --------------------------------------------

function HeroSkillLayer:create(params)
	local view = HeroSkillLayer.new()
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function HeroSkillLayer:initView(params)
	if self:init(true, 1) == false then
		MyPrint("HeroSkillLayer init error")
    	return false
	end
    self.m_heroId = params.heroId
    self:setHDPanelFlag(true)
    self:setTitleName(getLang("102539"))
	LuaController:call("doResourceByCommonIndex", 4, true)
	LuaController:call("doResourceByCommonIndex", 5, true)
	LuaController:call("doResourceByCommonIndex", 105, true)
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroSkillLayer.ccbi"
  	self.m_bIsPad = m_bIsPad
  	self.m_baseScale = 1.0
  	self.m_scaleBase = 1
  	if self.m_bIsPad then
  		self.m_scaleBase = 2.4
  		self.m_baseScale = 1.0
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroSkillLayer loadccb error")
		return false
	end

	local winSize = cc.Director:getInstance():getIFWinSize()
	local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    self:addChild(layer)
    --英雄半身像
    self.img_heroBody:removeAllChildren()
    local v = self.m_heroId
    local height = cc.Director:getInstance():getIFWinSize().height/self.m_scaleBase - 300
    local spriteHero = HeroManager.createHeroBody(v, height)
    self.img_heroBody:addChild(spriteHero)

    --英雄背景
    self.img_heroBg:removeAllChildren()
    local heroHeadBg = CCCommonUtilsForLua:getPropById(self.m_heroId, "background")..".png"
    local cf = CCLoadSprite:call("getSF",heroHeadBg)
    if cf == nil then
        MyPrint("hero background sprite is nil")
        heroHeadBg = "hero_bg_1.png"
    end
    local spriteBg = CCLoadSprite:createSprite(heroHeadBg)
    spriteBg:setScale(2)
    spriteBg:setAnchorPoint(cc.p(0.5, 0))
    self.img_heroBg:addChild(spriteBg)
 
  	self:addChild(nodeccb)
	layer:setContentSize(winSize)
	local addHeight = (winSize.height-self.m_bg:getContentSize().height * 2.4 ) / 2.4
	if not CCCommonUtilsForLua:isIosAndroidPad() then
		addHeight = winSize.height-self.m_bg:getContentSize().height
	end
	MyPrint("cjy addHeight ",addHeight)
	-- local addHeight = params.baseNode:getContentSize().height - self.m_bg:getContentSize().height
	self.img_heroBody:setPositionY(140-852)
	if addHeight > 0 then
		self.m_bg:setPositionY(self.m_bg:getPositionY() - addHeight)
		self.m_bg:setContentSize(CCSize(self.m_bg:getContentSize().width, self.m_bg:getContentSize().height + addHeight))
	    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
	    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
		layer:setPositionY(layer:getPositionY() - (winSize.height-self:getContentSize().height))
		self.img_heroBody:setPositionY(self.img_heroBody:getPositionY() - addHeight)
    	self.img_heroBg:setPositionY(-767 - addHeight)
    else
    	self.img_heroBg:setPositionY(-767)
	end
    -- layer:setPositionY(self.m_infoList:getPositionY())

  	local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_infoList:addChild(scrollView);
    end
    self.scrollView = scrollView
    
	self.ccbNode = nodeccb
	if self.m_bIsPad then
		nodeccb:setScale(2.4)
	end
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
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
    return true
end

function HeroSkillLayer:sortData()
	local data = CCCommonUtilsForLua:getGroupByKey("general_skill")
	local skillTable = HeroManager.getHeroSkillInfo()
	self.m_data = {}

	local heroList = HeroManager:getHeroInfo()
	if heroList == nil then
		return
	end

	local heroInfo = heroList[self.m_heroId]
	if heroInfo == nil then
		return
	end
	
	-- 判断英雄最大等级以及技能可学习等级来进行判断
	local heroMaxLevel = tonumber(heroInfo.max_level)
	MyPrint("heroMaxLevel ", heroMaxLevel)
	local tmp_data = {}
	for k,v in pairs(data) do
		local skillType = 0
    	if v.type ~= nil then
    		skillType = tonumber(v.type)
    	end
    	if skillType ~= 0 and skillType ~= 2 and v.general == self.m_heroId then
	    	local obtain = 0
			if skillTable ~= nil and skillTable[k] ~= nil then
				obtain = 1
			end
			local learn_lv = tonumber(v.learn_lv or 0)
			if learn_lv <= heroMaxLevel then
				tmp_data[k] = {skillId = k, obtain = obtain}
			end
			-- table.insert(self.m_data,{skillId = k, obtain = obtain})
    	end
  	end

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
		return a.obtain > b.obtain
	end
	table.sort(self.m_data, sortByObtain)
	dump(self.m_data, "HeroSkillLayer:sortData")
end

function HeroSkillLayer:refreshView()
  	self:sortData()
	if self.scrollView ~= nil then
		self.scrollView:getContainer():removeAllChildren()
		local cH = self.m_infoList:getContentSize().height
	    local height = 0
	    local mainNode = cc.Node:create();
	    for i,v in ipairs(self.m_data) do
	    	local cell = HeroSkillLayerCell:create(v.skillId,self.m_infoList,self.m_heroId)
	    	mainNode:addChild(cell)
	    	height = height + HeroSkillLayer_Cell_Height * self.m_baseScale
	    	cell:setPosition(cc.p(0, 0 - height))
	    	cell:setScale(self.m_baseScale)
	    end

	    self.scrollView:addChild(mainNode);
	    mainNode:setPosition(cc.p(0, height))
	    self.scrollView:setContentSize(CCSize(self.m_infoList:getContentSize().width,height))
	    self.scrollView:setContentOffset(CCPoint(0, cH - height))
	end

	local heroList = HeroManager:getHeroInfo()
	if heroList == nil then
		return
	end

	local heroInfo = heroList[self.m_heroId]
	if heroInfo == nil then
		return
	end

	if heroInfo.state == HeroState.Captured or heroInfo.state == HeroState.Dead then
		CCCommonUtilsForLua:call("setSpriteGray", self.m_talentSpr, true)
		CCCommonUtilsForLua:call("setSpriteGray", self.m_talentPtBg, true)
	end
	self.m_talentPtNode:setVisible(heroInfo.obtain)
	if heroInfo.obtain then
		self.m_talentPtNode:setVisible(heroInfo.talentPoint > 0)
		local moveDown1 = cc.MoveBy:create(0.2, ccp(0, -8))
		local delay1 = cc.DelayTime:create(0.4)
		self.m_talentPtNode:runAction(cc.RepeatForever:create(cc.Sequence:create(moveDown1, moveDown1:reverse(), delay1)))
		self.m_talentPtLabel:setString(tostring(heroInfo.talentPoint))
	end
	self.m_talentLabel:setString(getLang("160112")) -- 天赋
	self.m_talentDesc:setString(getLang("169738")) -- 英雄技能从天赋中学习

	self.m_skillLabel:setString(getLang("169739")) -- 专有技能
	if heroInfo.base_skill then
		local baseTbl = string.split(tostring(heroInfo.base_skill), ";")
		for i=1,#baseTbl do
			local name = CCCommonUtilsForLua:call("getPropById", baseTbl[i], "name")
            local description = CCCommonUtilsForLua:call("getPropById", baseTbl[i], "description")
            local baseNum = CCCommonUtilsForLua:call("getPropById", baseTbl[i], "base")
            local pic = CCCommonUtilsForLua:call("getIcon", baseTbl[i])
            local spr = CCLoadSprite:createSprite(pic)
            spr:setScale(0.65)
            if heroInfo.obtain == true then
                if heroInfo.state == HeroState.Dead or heroInfo.state == HeroState.Captured then
                    CCCommonUtilsForLua:call("setSpriteGray", spr, true)
                end
            end
            if i == 1 then
                self.m_skillNode2:setVisible(false)
                self.m_skillLv1:setString("1")
                self.m_skillDesc1:setString(getLang(description))
                -- self.m_skillAdd1:setString("+"..baseNum)
                -- self.m_skillAdd1:setPositionX(self.m_skillDesc1:getPositionX() + self.m_skillDesc1:getContentSize().width / 2)
                self.m_skillPic1:removeAllChildren()
                self.m_skillPic1:addChild(spr)
            elseif i == 2 then
                self.m_skillNode2:setVisible(true)
                self.m_skillLv2:setString("1")
                self.m_skillDesc2:setString(getLang(description))
                -- self.m_skillAdd2:setString("+"..baseNum)
                -- self.m_skillAdd2:setPositionX(self.m_skillDesc2:getPositionX() + self.m_skillDesc2:getContentSize().width / 2)
                self.m_skillPic2:removeAllChildren()
                self.m_skillPic2:addChild(spr)
            end
		end

		if #baseTbl == 1 then
			self.m_skillNode1:setPositionX(320)
		end
	end

	self.m_skillTitle:setString(getLang("118000")) -- 主动技能
end

function HeroSkillLayer:onClickTalent()
	local luaPath = "game.hero.NewUI_v2.HeroTalentView"
    local herotalent = Drequire(luaPath):create(self.m_heroId, "")
    PopupViewController:addPopupInView(herotalent)
end

function HeroSkillLayer:onEnter()
	UIComponent:call("showPopupView",9)
	self:refreshView()
	MyPrint("HeroSkillLayer:onEnter")
	local function onRefresh( ref )
		self:refreshView()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_refresh")
	MyPrint("HeroSkillLayer:onEnter registerScriptObserver")
end

function HeroSkillLayer:onExit()
	if self.m_talentPtNode then
		self.m_talentPtNode:stopAllActions()
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_refresh")
end

function HeroSkillLayer:onTouchBegan(x, y)
	-- if isTouchInside
	-- end
	-- return false(self.m_infoList,x,y) then
		return true
end

function HeroSkillLayer:onTouchMoved(x, y)
end

function HeroSkillLayer:onTouchEnded(x, y)
end

return HeroSkillLayer







