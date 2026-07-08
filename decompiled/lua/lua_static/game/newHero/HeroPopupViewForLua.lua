local HeroPopupViewForLua = class("HeroPopupViewForLua",
	function ()
		return PopupBaseView:call("create",0)
	end)

HeroPopupViewForLua.__index = HeroPopupViewForLua

local HeroPopupCell = class("HeroPopupCell",
	function()
		return CCTableViewCell:new()
	end
)
HeroPopupCell.__index = HeroPopupCell

local DynamicResource_HERO = "hero"

local HeroPopupBtnCell = Drequire("game.newHero.HeroBtnCellForLua")

local HeroEventCell = Drequire("game.newHero.HeroEventCell")
local newHeroCellForLua = Drequire("game.newHero.newHeroCellForLua")

local  skillDescNodeOriY = 190
local  skillDescNodeWidth = 500
local  skillDescNodeHeght = 120
local  skillDescNodeOffset = 160
local HEROES_INFO_UPDATE = "HEROES_INFO_UPDATE"
local MAX_SKILL_COUNT = 6
local MHeroStage_UNKOWN = 0
local MHeroStage_EXP = 1
local MHeroStage_Item = 2
local MHeroStage_Event = 3
local MHeroStage_MAXLV = 4

--------------------HeroPopupViewForLua Start--------------------
function HeroPopupViewForLua:create()
	local view = HeroPopupViewForLua.new()
	--Drequire("game.newHero.HeroPopupViewForLua_ui"):create(view,0)
	require("game.newHero.HeroPopupViewForLua_ui"):create(view,0)
	if view:initView() then 
	 	return view 
	end
end

function HeroPopupViewForLua:initView()

	--检查资源是否已下载
	if not (CCLoadSprite:call("loadDynamicResourceByName", DynamicResource_HERO)) then
		dump("loadDynamicResourceByName(DynamicResource_HERO) == false")
		return false
	end

	CCLoadSprite:call("doResourceByCommonIndex",5,true)
	CCLoadSprite:call("doResourceByCommonIndex",7,true)
	CCLoadSprite:call("doResourceByCommonIndex",8,true)
	CCLoadSprite:call("doResourceByCommonIndex",105,true)
	CCLoadSprite:call("doResourceByCommonIndex",500,true)
	CCLoadSprite:call("doResourceByCommonIndex",502,true)
	CCLoadSprite:call("doResourceByCommonIndex",504,true)
	CCLoadSprite:call("doResourceByCommonIndex",509,true)
	
	local realSize = cc.Director:getInstance():getIFWinSize()
	self.m_curHeroIdx = 1
	self:setIsHDPanel(true)
	self:generateData()
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	--self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			return self:onTouchMoved(x,y)
		else
			self:onTouchEnded(x, y)
		end
	end
	if #self.m_data == 0 then
		dump(#self.m_data,"hero m_data.size() == 0")
		return false
	end
	self.ui:setTableViewDataSource("m_heroListTableView",self.m_data)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.ui.m_baseNode:setScale(2.4)
		self.ui.m_touchNode:setScale(2.4)
		local nodeSize = CCSize(self.ui.m_listNode:getContentSize().width*2.4,self.ui.m_listNode:getContentSize().height*2.4)
		self.ui.m_listNode:setContentSize(nodeSize)
		self.ui.m_listNode:getParent():setScale(0.417)

	end

	
	self.m_enumView = CCTableView:create(self.ui.m_heroListNode:getContentSize())
	self.m_enumView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_enumView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_enumView:reloadData()
	self.m_enumView:setDelegate()
	self.ui.m_heroListNode:addChild(self.m_enumView)

	self.m_waitInterface = nil

	--按钮和文本
	self:setBtnAndLabel()

	self.m_clipNode = CCClipNode:call("create1", self.ui.m_clipFatherNode:getContentSize())
	self.ui.m_progress:removeFromParent()
	self.m_clipNode:addChild(self.ui.m_progress)
	self.ui.m_clipFatherNode:addChild(self.m_clipNode)

	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	HeroController:call("startGetMyHeroesInfo")
	--self.ui.m_leftArr:setVisible(false)
	self.ui.m_leftArr:setVisible(true)
	--self.ui.m_rightArr:setVisible(false)
	self.ui.m_rightArr:setVisible(true)
	local fi1 = cc.FadeIn:create(1)
	local fo1 = cc.FadeOut:create(1)
	local seq =cc.Sequence:create(fi1,fo1,nil)
	local rp1 = cc.RepeatForever:create(seq)
	self.ui.m_rightArr:runAction(rp1)

	local fi2 = cc.FadeIn:create(1)
	local fo2 = cc.FadeOut:create(1)
	local seq1 =cc.Sequence:create(fi2,fo2,nil)
	local rp2 = cc.RepeatForever:create(seq1)
	self.ui.m_leftArr:runAction(rp2)

	--技能描述信息scrollView
	local descBtnSize = self.ui.m_skillDescBtn:getContentSize()
	local descSize = self.ui.m_desTxtBg:getContentSize()
	local viewSize = CCSize(descSize.width - 60,descSize.height - descBtnSize.height - 20)

	self.m_scrollView = cc.ScrollView:create()
	self.m_scrollView:setViewSize(viewSize)
	self.m_scrollView:setDirection(1)
	self.m_scrollView:setPosition(40,descBtnSize.height)
	self.m_scrollViewNode = CCNode:create()
	self.m_scrollView:addChild(self.m_scrollViewNode)
	self.ui.m_skillDescScroll:addChild(self.m_scrollView)

	self.m_scrollView:setContentSize(CCSize(viewSize.width,0))
	self.m_scrollView:setContentOffset(CCPoint(0, self.m_scrollView:getViewSize().height - viewSize.height-10))

	self.popstate = false
	self.m_bOnGetMsgHeroUpdate = false
	self:initLayout()
	self.ui.m_heroListTableView:reloadData()
	return true
end


function HeroPopupViewForLua:onGetMsgHeroUpdate(pObj)
	self.m_bOnGetMsgHeroUpdate = true
	self:generateData()
	self:reloadAdColumnView()
	self:refreshView()
	self.m_bOnGetMsgHeroUpdate = false
end

function HeroPopupViewForLua:onEnter()
	self:refreshBottom()
	self:onGetMsgHeroUpdate(pObj)
	local function callback1(pObj) self:onGetMsgHeroUpdate(pObj) end
	local function callback2(pObj) self:onClickHeroIcon(pObj) end


	local handler1 = self:registerHandler(callback1)
	local handler2 = self:registerHandler(callback2)

	CCSafeNotificationCenter:registerScriptObserver(self, handler1, HEROES_INFO_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self,handler2,"onClickHeroIcon")
end

function HeroPopupViewForLua:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,HEROES_INFO_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self,"onClickHeroIcon")
end

--加载英雄图片
function HeroPopupViewForLua:initLayout()
	local function createFunc(index)
		if index >= 0 and index < #self.m_data then
        	return HeroPopupCell.new():create(self.m_data[index+1])
        end
    end

    local function refreshFunc(cell, index)
        cell:setData(self.m_data[index+1])
    end

    local function cellMoveEvent(cell, index)
	    self.m_curHeroIdx = index + 1
    	self:refreshView()
    end

    --TableViewPage
    self.m_tableViewList = require("game.utility.TableViewPage").new({
    	size = self.ui.m_listNode:getContentSize(),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.m_data,
        cellSize    = self.ui.m_listNode:getContentSize(),
    })

    self.ui.m_listNode:addChild(self.m_tableViewList)

end

function HeroPopupViewForLua:generateData()
	self.m_data = {} -- vector<int>
	local vector = HeroController:call("getAllCurHeroForLua")
	--dump(vector,"hanxiao self,m_data")
	if vector ~= nil then
		self.m_data = vector
	end
	if self.m_curHeroIdx > #self.m_data then
		self.m_curHeroIdx = self.m_curHeroIdx - 1
	end
	self.m_curHeroIdx = math.max(1,self.m_curHeroIdx)
end

--根据当前idx获取heroinfo
function HeroPopupViewForLua:getCurHeroInfo()
	if self.m_curHeroIdx > #self.m_data or self.m_curHeroIdx < 1 then
		return nil
	end
	local heroId = self.m_data[self.m_curHeroIdx]
	local info = HeroController:call("getHeroInfoByHeroId",tonumber(heroId))
	return info
end

--刷新界面 整体  根据当前的英雄显示界面
function HeroPopupViewForLua:refreshView()
	self:refreshLabel()
	self:refreshTypeModule()
	self:refreshProModule()
	self:refreshSkill()
	self:refreshBottom()
	self:resetArrow()
	self:unlockNewHero()
	self:onTouchSkillDescBtn()
	
end

function HeroPopupViewForLua:onClickCloseBtn( )
	PopupViewController:call("removePopupView", self)
end

function HeroPopupViewForLua:onClickBtn()
	if self.m_curHeroIdx < 1 or self.m_curHeroIdx > #self.m_data then
		return
	end

	HeroController:call("startConsumeGoods",tonumber(self.m_data[self.m_curHeroIdx]))
	self.ui.m_btn:setTouchEnabled(false)
	-- body
end

function HeroPopupViewForLua:onClickHeroIcon(dict)
	if dict == nil then return end
	local heroId = dict:valueForKey("heroId"):intValue()
	for k,v in pairs(self.m_data or {}) do
		if v == heroId then
			self.m_curHeroIdx = k
		end
	end
	self:refreshView()
	self.m_tableViewList:getContainer():stopAllActions()
	self.m_tableViewList:moveNextCell(self.m_curHeroIdx-1,false)	
end

function HeroPopupViewForLua:onTouchBegan(x,y)
	for k,v in pairs(self.nameVec or {}) do
		local baseSkillNode = self.ui.m_baseSkillNode:getChildByTag(k)
		local bgNode = baseSkillNode:getChildByTag(1)
		if isTouchInside(bgNode,x,y) then
			if self.m_tipNode == nil then
				self.m_tipNode = CommonItemDescNode:call("create", self.nameVec[k], self.desVec[k], false)
				self:addChild(self.m_tipNode)
			end

            local size = self.m_tipNode:getContentSize()
            local isHD = CCCommonUtilsForLua:call("isIosAndroidPad")
            local winSize = cc.Director:getInstance():getIFWinSize()
            if isHD then
            	self.m_tipNode:setScale(2.4)
            	size.width = size.width * 2.4
            	size.height = size.height * 2.4
            end
            local pos = CCPoint(x,y)
            if ((x - size.width/2 - 10) < 0 )then
            	pos.x = size.width/2 + 10
            elseif ((x + size.width/2 +20) > winSize.width) then
            	pos.x = winSize.width - 20 - size.width/2
            end
            pos.y = pos.y + size.height
            self.m_tipNode:setPosition(pos)
			return true
		end
	end
	self.tempValue = false
	if isTouchInside(self.ui.m_leftArr,x,y) and self.m_curHeroIdx > 1 and self.m_curHeroIdx <= #self.m_data then
		return true
	elseif isTouchInside(self.ui.m_rightArr,x,y) and self.m_curHeroIdx >= 1 and self.m_curHeroIdx < #self.m_data then
		return true
	elseif isTouchInside(self.ui.m_touchNode,x,y) then
		self.tempValue = true
	elseif isTouchInside(self.ui.n_touchNode,x,y) == false then
		return true
	end

	return false
end

function HeroPopupViewForLua:onTouchMoved(x,y)

end

function HeroPopupViewForLua:onTouchEnded(x,y)
	if self.m_tipNode then
		self.m_tipNode:removeFromParentAndCleanup(true)
		self.m_tipNode = nil
		return
	end
	local dis = 10
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		dis = 24
	end
	if isTouchInside(self.ui.m_leftArr,x,y) then
		local idx = self.m_curHeroIdx - 2
		self.m_tableViewList:getContainer():stopAllActions()
		self.m_tableViewList:moveNextCell(idx,false)
	elseif isTouchInside(self.ui.m_rightArr,x,y) then
		local idx = self.m_curHeroIdx
		self.m_tableViewList:getContainer():stopAllActions()
		self.m_tableViewList:moveNextCell(idx,false)
	elseif isTouchInside(self.ui.m_touchNode,x,y)==false and self.tempValue==false then
		PopupViewController:call("removePopupView", self)
	end

end

function HeroPopupViewForLua:tableCellTouched( ... )
	-- body
end

--重载广告栏控件
function HeroPopupViewForLua:reloadAdColumnView( ... )
	self.ui:setTableViewDataSource("m_heroListTableView",self.m_data)
end

--刷新标题
function HeroPopupViewForLua:refreshLabel()
	self.ui.m_titleLabel:setString("")
	local info = self:getCurHeroInfo()
	if not info then
		return
	end

	self.ui.m_titleLabel:setString(getLang(info:call("getNameDia")))
	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))

	if minfo~= nil then
		self.ui.m_unlockNode:setVisible(false)
		self.ui.m_powerNode:setVisible(true)
		self.ui.m_powerLabel:setString(getLang("155054",CC_CMDITOA(info:call("getPower"))))

	else
		self.ui.m_unlockNode:setVisible(false)
		self.ui.m_powerNode:setVisible(false)
	end
end

--刷新类型部分
function HeroPopupViewForLua:refreshTypeModule( )
	self.ui.m_typeNode:setVisible(false)
	self.ui.m_lvLabel:setString("")
	self.ui.m_typeIconNode:removeAllChildren()
	local info = self:getCurHeroInfo()

	if not info then
		return
	end
	self.ui.m_typeNode:setVisible(true)
	local spr = CCLoadSprite:call("createSprite",info:call("getTypeIcon"))
	CCCommonUtilsForLua:call("setSpriteMaxSize",spr,40,true)
	self.ui.m_typeIconNode:addChild(spr)
	self.ui.m_lvLabel:setString("Lv."..CC_ITOA(info:call("getLevel")))
end

--刷新进度条部分
function HeroPopupViewForLua:refreshProModule()
	self.ui.m_barNode:setVisible(false)
	local info = self:getCurHeroInfo()
	
	if not info then
		return
	end

	self.ui.m_proLabel:setString("")
	self.ui.m_barNode:setVisible(true)
	local totalExp = info:call("getUpExp")
	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
	local pro = 0
	local t_str = ""
	local labelcolor = cc.c3b(255, 237, 219)
	local procolor = cc.c3b(255, 255, 255)
	if minfo then --myHero
		local curExp = minfo:call("getExp")
		--dump(curExp,"hanxiao curExp is")

		t_str = CC_ITOA(curExp).."/"..CC_ITOA(totalExp)
		if totalExp ~= 0 then
			pro = curExp / totalExp
			if pro > 1 then
				pro = 1
			end

		end
	else
		t_str = "0/"..CC_ITOA(totalExp)
		labelcolor = cc.c3b(0, 0, 0)
		procolor = cc.c3b(0, 0, 0)
	end

	if totalExp == 0 then
		t_str = "MAX"
		pro = 1
	end
	self.ui.m_proLabel:setString(t_str)
	self.ui.m_proLabel:setColor(labelcolor)
	self.ui.m_progress:setColor(procolor)
	self.m_clipNode:setContentSize(CCSize(self.ui.m_clipFatherNode:getContentSize().width * pro,self.ui.m_clipFatherNode:getContentSize().height))


end

--刷新技能部分
function HeroPopupViewForLua:refreshSkill( )
	local heroId = 0
	if self.m_curHeroIdx <= #self.m_data and self.m_curHeroIdx >= 1 then
		heroId = self.m_data[self.m_curHeroIdx]
	end
	local info = HeroController:call("getInstance"):call("getHeroInfoByHeroId",heroId)
	if info == nil then
		return
	end
	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
	self.ui.m_skillDescSign:setFlipY(true)
	self.isFlipY = true

	if minfo and minfo:call("getMyHeroStage") == MHeroStage_Item then
		self.ui.m_skillDescSign:setFlipY(false)
		--self.isFlipY = false
	end
	if minfo and minfo:call("getMyHeroStage") == MHeroStage_MAXLV then
		self.ui.m_skillDescSign:setFlipY(false)
		self.isFlipY = false
	end

	local skillCount = info:call("getSkillCnt")
	if skillCount > MAX_SKILL_COUNT then skillCount = MAX_SKILL_COUNT end

	self.nameVec = {}
	self.desVec = {}
	local key_switch
	local skillLabelNode = CCNode:create()
	for i=1,MAX_SKILL_COUNT do
		key_switch = true
		local baseSkillNode = self.ui.m_baseSkillNode:getChildByTag(i)
		if baseSkillNode == nil then
			return
		end

		local bgNode = baseSkillNode:getChildByTag(1)		
		local iconNode = baseSkillNode:getChildByTag(2)
		local lockNode = baseSkillNode:getChildByTag(3)
		local lockBg = baseSkillNode:getChildByTag(4)
		local lockLabel = baseSkillNode:getChildByTag(666)

		if i > skillCount then
			CCCommonUtilsForLua:call("setSpriteGray",bgNode,true)
			lockNode:setVisible(true)
			key_switch = false
		end

		if key_switch then
			local skillInfo = info:call("getSkillInfoByIdx",i-1)
			if not skillInfo then
				break
			end

			iconNode:removeAllChildren()
			local pic = skillInfo:call("getPicName")..".png"
			local skillSpr = CCLoadSprite:call("createSprite",pic)
			iconNode:addChild(skillSpr)
			CCCommonUtilsForLua:call("setSpriteMaxSize",skillSpr,66,true)

			--解锁等级
			lockLabel:setString(getLang("155052",CC_ITOA(skillInfo:call("getUnLockLv"))))
			local desLabel=""
			local isActivity = false
			local skillNode = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(450,70))
			if minfo and minfo:call("isGraspSkillIdx",i-1) then
				isActivity = true
				desLabel = desLabel..getLang(skillInfo:call("getNameDia"))..":"
				desLabel = desLabel..getLang(skillInfo:call("getDesDia"),skillInfo:call("getDesPara"))..""
				skillNode:setString(desLabel)
				skillNode:setColor(cc.c3b(33, 255, 6))

			else
				desLabel = desLabel..getLang(skillInfo:call("getNameDia"))..":" --redColor
				desLabel = desLabel..getLang(skillInfo:call("getDesDia"),skillInfo:call("getDesPara")).."("
				desLabel = desLabel..getLang("155053",CC_ITOA(skillInfo:call("getUnLockLv")))..")"
				skillNode:setString(desLabel)
				skillNode:setColor(cc.c3b(252, 33, 0))
			end
			skillNode:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
			skillLabelNode:addChild(skillNode)
			skillNode:setTag(i)
			skillNode:setPositionY(48*(MAX_SKILL_COUNT-i))

			self.nameVec[#self.nameVec+1] = getLang(skillInfo:call("getNameDia"))
			self.desVec[#self.desVec+1] = getLang(skillInfo:call("getDesDia"),skillInfo:call("getDesPara"))
			lockNode:setVisible(not isActivity)
			lockBg:setVisible(not isActivity)
			lockLabel:setVisible(not isActivity)
		end

	end

	skillLabelNode:setPositionX(self.ui.m_skillDescSign:getPositionX()-30)
	self.m_scrollViewNode:removeAllChildren()
	self.m_scrollViewNode:addChild(skillLabelNode)
	self.m_skillOffset = nil
	self.m_skillOffset = skillLabelNode:getChildByTag(1)
	self.m_scrollView:setContentSize(CCSize(self.m_skillOffset:getContentSize().width,self.m_skillOffset:getContentSize().height*4))

end

--刷新下部 包括按钮 道具 事件 等等
function HeroPopupViewForLua:refreshBottom()
	self.ui.m_btn:setVisible(false)
	self.ui.m_lockLabel:setString("")
	self.ui.m_goodsMountNode:removeAllChildren()
	self.ui.m_lvUpgradeNode:setVisible(false)

	local info = self:getCurHeroInfo()
	if not info then
		self.ui.m_resMountNode:removeAllChildren()
		return
	end

	local minfo = HeroController:call("getInstance"):call("getMyHeroInfoByGroup",info:call("getGroupId"))
	if minfo then
		local stage = minfo:call("getMyHeroStage")
		if stage == MHeroStage_EXP or stage == MHeroStage_MAXLV then

			local nHeroId = info:call("getHeroId")
			--dump(nHeroId,"hanxiao nHeroId is")
			local vs = self:getResToExpArr(nHeroId)

			if self.m_bOnGetMsgHeroUpdate and not self:isBottomResDataChanged(nHeroId,vs) then
				if HeroController:call("getInstance"):call("isResToExpOk") then
					local children = self.ui.m_resMountNode:getChildren()
					for k,v in pairs(children) do
						if v and v:doResToExp() then
							HeroController:call("getInstance"):call("setResToExpOk",false)
							break
						end

					end

				end
			else
				self.ui.m_resMountNode:removeAllChildren()
				for k, v in pairs(vs or {}) do
					local cell = HeroPopupBtnCell.new():create(vs[k],nHeroId)
					if cell ~= nil then
                    	if k%2 ~= 0 then
                    		cell:setPositionX(-122)
                    	else
                    		cell:setPositionX(122)
                    	end
                    	if k > 2 then
                    		cell:setPositionY(-44)
                    	else
                    		cell:setPositionY(44)
                    	end
                    	self.ui.m_resMountNode:addChild(cell)
					end
				end

			end
			self.m_nOldHeroId = nHeroId
			self.m_oldBottomResData = vs

		elseif stage==MHeroStage_Item then
			self.ui.m_resMountNode:removeAllChildren()
			self:refreshUpgradeView()
		elseif stage==MHeroStage_Event then
			self.ui.m_resMountNode:removeAllChildren()
			local totalEventCnt = info:call("getUpEventCnt")
			for k=1,totalEventCnt do
				local cell = HeroEventCell:create(info:call("getHeroId"),k-1)
				if cell ~= nil then
					totalEventCnt = math.min(totalEventCnt,3)
					local totalH = (totalEventCnt-1)*50
					cell:setPositionX(0)
					cell:setPositionY(totalH*0.5 - (k-1)*50)
					self.ui.m_resMountNode:addChild(cell)
				end
			end
		else
			self.ui.m_resMountNode:removeAllChildren()
		end
	else
		self.ui.m_resMountNode:removeAllChildren()
		self.ui.m_lockLabel:setString(info:call("getUnLockStr"))
	end

end

function HeroPopupViewForLua:getResToExpArr(heroId)
	local resTable = {}

	local v1 = splitString(CCCommonUtilsForLua:call("getPropById",CC_ITOA(heroId),"resource_type"),";")
	local v2 = splitString(CCCommonUtilsForLua:call("getPropById",CC_ITOA(heroId),"resource_once"),";")
	local v3 = splitString(CCCommonUtilsForLua:call("getPropById",CC_ITOA(heroId),"exp_once"),";")

	local minSize = math.min(math.min(#v1,#v2),#v3)
	for i=1,minSize do
		local tempData = {}
		tempData["resType"] = v1[i]
		tempData["resCount"] = v2[i]
		tempData["expCount"] = v3[i]
		table.insert(resTable,tempData)
	end
	-- table.sort( resTable, function(a,b)
	-- 	return a["resType"] < b["resType"]
	-- end)
	return resTable

end


--升级按钮对应的数据是否发生变化
function HeroPopupViewForLua:isBottomResDataChanged(heroId, data)
	if self.m_oldBottomResData == nil then return true end
	if #data ~= #self.m_oldBottomResData or self.m_nOldHeroId ~= heroId then
		return true
	end
	--dump(self.m_oldBottomResData,"hanxiao m_oldBottomResData is")
	for k1,v1 in pairs(data or {}) do
		local bFind = false
		for k2, v2 in pairs(self.m_oldBottomResData or {}) do
			if v1["resType"] == v2["resType"] and v1["resCount"] == v2["resCount"] and v1["expCount"] == v2["expCount"] then
				bFind = true
				break
			end
		end

		if not bFind then return true end
	end
	return false
end

--左右两个箭头,永远显示
function HeroPopupViewForLua:resetArrow()
    if self.m_curHeroIdx > 1 and self.m_curHeroIdx <= #self.m_data then
    	self.ui.m_leftArr:setVisible(true)
    else
    	self.ui.m_leftArr:setVisible(false)
    end

    if self.m_curHeroIdx >=1 and self.m_curHeroIdx <#self.m_data then
    	self.ui.m_rightArr:setVisible(true)
    else
    	self.ui.m_rightArr:setVisible(false)
    end
end

function HeroPopupViewForLua:unlockNewHero()
	if self.m_curHeroIdx < 1 or self.m_curHeroIdx > #self.m_data then
		return
	end
	HeroController:call("getInstance"):call("unlockNewHero",self.m_data[self.m_curHeroIdx])
end

--按钮和提示
function HeroPopupViewForLua:setBtnAndLabel()
	self.ui.m_maxLabel:setString(getLang("139098"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_getMoreBtn,getLang("102153"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn,getLang("102270"))
end

--刷新英雄道具升级界面
function HeroPopupViewForLua:refreshUpgradeView()
	self.ui.m_lvUpgradeNode:setVisible(true)
	if self.m_waitInterface ~= nil then
		self.m_waitInterface:call("remove")
		self.m_waitInterface=nil
	end
	local info = self:getCurHeroInfo()
	if info == nil then
		self.ui.m_lvUpgradeNode:setVisible(false)
	end

	local ginfo = info:call("getUpItemInfoByIdx",0)
	if ginfo == nil then
		self.ui.m_lvUpgradeNode:setVisible(false)
		return
	end

	local tinfo = ToolController:call("getToolInfoForLua", ginfo:call("getItemId"))
	if tinfo == nil then
		self.ui.m_lvUpgradeNode:setVisible(false)
		return
	end
	CCCommonUtilsForLua:call("createGoodsIcon",ginfo:call("getItemId"),self.ui.m_upItemNode,CCSize(30,30))
	self.ui.m_itemNameLabel:setString(tinfo:call("getName"))

	local label = ""
	label = label..CC_ITOA(tinfo:call("getCNT"))
	label = label.."/"
	label = label..CC_ITOA(ginfo:call("getNeedCnt"))
	self.ui.m_itemNumLabel:setString(label)

	if (tinfo:call("getCNT") >= ginfo:call("getNeedCnt")) then
		self.ui.m_itemNameLabel:setColor(cc.c3b(186, 255, 28))
		self.ui.m_itemNumLabel:setColor(cc.c3b(186, 255, 28))
	else
		self.ui.m_itemNameLabel:setColor(cc.c3b(236, 39, 0))
		self.ui.m_itemNumLabel:setColor(cc.c3b(236, 39, 0))
	end
end

function HeroPopupViewForLua:onTouchSkillDescBtn( )

    if self.isFlipY then
    	--已展开，收回
    	self.ui.m_skillDescSign:setFlipY(false)
    	self.ui.m_skillDescScroll:setPositionY(skillDescNodeOriY)
    	self.m_scrollView:setViewSize(CCSize(skillDescNodeWidth,skillDescNodeHeght-30))
    	self.ui.m_btnUnionNode:setVisible(true)
    	self:refreshBottom()
    else
    	self.ui.m_skillDescSign:setFlipY(true)
    	self.ui.m_skillDescScroll:setPositionY(skillDescNodeOriY - skillDescNodeOffset)
    	self.m_scrollView:setViewSize(CCSize(skillDescNodeWidth, skillDescNodeHeght - 30 + skillDescNodeOffset))
    	self.ui.m_btnUnionNode:setVisible(false)
    	self.ui.m_lvUpgradeNode:setVisible(false)
    end
    self.isFlipY = not self.isFlipY
    self.m_scrollView:setContentOffset(CCPoint(0, self.m_scrollView:getViewSize().height-self.m_skillOffset:getContentSize().height*4 - 10))
    self.ui.m_desTxtBg:setContentSize(CCSize(self.ui.m_desTxtBg:getContentSize().width,self.m_scrollView:getViewSize().height + 40))
end


function HeroPopupViewForLua:onGetMoreBtnClick()
	local info = self:getCurHeroInfo()
	if info == nil then
		return
	end
	local ginfo = info:call("getUpItemInfoByIdx",0)
	if ginfo==nil then
		return
	end

	local itemId = ginfo:call("getItemId")
	local needNum = ginfo:call("getNeedCnt")
	self:retain()
    PopupViewController:call("removePopupView", self)
    PopupViewController:call("pushPop", self, true)
    self:release()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("BatchBuyItemView"), "name")
    dict:setObject(CCString:create(itemId), "itemId")
    dict:setObject(CCString:create(needNum), "value")
    LuaController:call("openPopViewInLua", dict)
end

function HeroPopupViewForLua:onUpgradeBtnClick()
	if self.m_curHeroIdx < 1 or self.m_curHeroIdx > #self.m_data then
		return
	end

	if self.m_waitInterface then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end

	--self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_upgradeBtn)
	HeroController:call("getInstance"):call("startConsumeGoods",self.m_data[self.m_curHeroIdx])
	self.ui.m_btn:setEnabled(false)
end

--------------------HeroPopupViewForLua End--------------------


-------------------------HeroPopupCell Start-------------------------
function HeroPopupCell:create(heroId)
	self:setContentSize(CCSize(532, 206))
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self:setScale(2.4)
	end
	local bgSpr = CCLoadSprite:call("createSprite","hero_bg.png")
	bgSpr:setAnchorPoint(CCPoint(0,0))
	bgSpr:setPositionY(-10)
	self:addChild(bgSpr)
	self.m_iconNode = cc.Node:create()
	self.m_iconNode:setPosition(self:getContentSize().width*0.5,self:getContentSize().height*0.5 - 10)
	self:addChild(self.m_iconNode)
	self:setData(heroId)
	return self
end

function HeroPopupCell:setData(heroId)
	self.m_heroId = heroId
	self.m_iconNode:removeAllChildren()
	local info = HeroController:call("getInstance"):call("getHeroInfoByHeroId",self.m_heroId)
	if info == nil then
		return
	end
	local spr = CCLoadSprite:call("createSprite",info:call("getNativePicStr"))
	spr:setAnchorPoint(CCPoint(0.5,0.5))
	self.m_iconNode:addChild(spr)
end


return HeroPopupViewForLua

