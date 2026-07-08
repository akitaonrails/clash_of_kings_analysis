
local CrownTopViewCell2023 = class("CrownTopViewCell2023",
    function()
        return cc.Layer:create()
    end
)
CrownTopViewCell2023.__index = CrownTopViewCell2023
local CrownSmallCell = Drequire("game.crown.CrownSmallCell")

function CrownTopViewCell2023:create(info,parentNode)
    CCLoadSprite:call("loadDynamicResourceByName", "imperial_crown_face")
    local ret = CrownTopViewCell2023.new()
    local parentSize = parentNode:getContentSize()
    if parentSize.height < 920 then
        parentSize.height = 920
    end
    Drequire("game.crown.CrownTopViewCell2023_ui"):create(ret, 0, parentSize)
    ret:initView(info,parentNode)
    return ret
end

function CrownTopViewCell2023:initView(info,parentNode)
    self.crownManager = require("game.crown.CrownManager")
    self.dominionMaxPage = self.crownManager.getDominionMaxPage()
    self.curPageIdx = 1
	self.prePageIdx = self.curPageIdx
    self.crownNodes = {}
    self.sortDominionList = self.crownManager.getSortDominionList()

    -- dump(info,"CrownTopViewCell2023:initView+++")
    local picName = "ICF_crownNewBg.png"
    local spr = nil
    local icon = CCLoadSprite:call("getSF", picName)
    if icon then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5, 1)
        spr:setPositionY(70)
        self.ui.m_nodeBg:addChild(spr)
    else
        dump(picName, "error+++:bg icon is not found")
    end
    LuaScriptGuideController:getInstance():addUI("ArtifactMain_INF_1", self.ui.m_btnCrown4)
    self:initParticles() 
    self:initScrollView()
    self:initPageNode()

    self.ui.m_propLabel:setString(getLang("5600225"))
    -- self.ui.m_propLabelL:setString(getLang("5600225"))
    -- self.ui.m_propLabelR:setString(getLang("5600231"))

    self.m_isFreyrShipOpen = CCCommonUtilsForLua:isFunOpenByKey("FreyrShipOpen")
    self.ui.m_crownNode4:setVisible(self.m_isFreyrShipOpen)
    if self.m_isFreyrShipOpen then
        self.ui.m_crownNode2:setPosition(cc.p(-225, -310))
        self.ui.m_crownNode3:setPosition(cc.p(225, -310))
    else
        self.ui.m_crownNode2:setPosition(cc.p(-180, -150))
        self.ui.m_crownNode3:setPosition(cc.p(180, -150))
    end
end

function CrownTopViewCell2023:initParticles()
    --粒子效果
    self.ui.m_particleNode:removeAllChildren()
    local params = {}
    params.tblParticles ={"ICF_dot_blue.plist","ICF_dot_yellow.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    -- params.scale = 1
    self.ui.m_particleNode:addChild(createParticlesNode(params))
end

function CrownTopViewCell2023:updateView()
    if self.tblRestoreInfo then 
        self:doBackViewAni() 
    end
    local dominionCfgIndex = "1"
    if not table.isNilOrEmpty(self.sortDominionList) then
        dominionCfgIndex = self.sortDominionList[self.curPageIdx].index
    end
    self.dominionCfgIndex = dominionCfgIndex
    -- 神域
    self:updateDominion(dominionCfgIndex)
    self.ui.m_particleNode:setVisible(not self.dominionLock)

    local hasActiveCrown = false
    
    local sourceData = self.crownManager.getCrownSamllCellData2023(2, tonumber(dominionCfgIndex))
    self.sourceData = sourceData
    -- dump(sourceData, "CrownTopViewCell2023:updateView+++",10)
    local tblNewPositions = {}
    local crownCount = #sourceData
    if crownCount == 2 and not self.tblRestoreInfo then 
        tblNewPositions[1]={x=-180, y=-280} 
        tblNewPositions[2]={x=180, y=-280}
    end

    -- Dprint('self.dominionLock:', self.dominionLock)
    for k,info in pairs(sourceData) do 
        local node = self.ui["m_crownNode"..info.index]
        if not node then
            break
        end
        local picNode = self.ui["m_nodePic"..info.index]
        if not self.crownNodes[info.index] then
            local smallCell = CrownSmallCell:create()
            smallCell:ignoreAnchorPointForPosition(false)
            smallCell:setAnchorPoint(0.5, 0.5)
            picNode:addChild(smallCell)
            self.crownNodes[info.index] = smallCell
		end
		self.crownNodes[info.index]:refreshCell(info)
        
        local btn = self.ui["m_btnCrown"..info.index]
        local btnImg = (info.orgState ~= self.crownManager.crownState_notHave) and "Common666_butten_lv_xiao2.png" or "Common666_butten_cheng_xiao2.png"
        CCCommonUtilsForLua:call("setButtonSprite", btn, btnImg) 
        if info.crownId == "30033503" and not self.m_isFreyrShipOpen then 
            node:setVisible(false)
        else
            node:setVisible(true)
        end
        if info.index == 5 then 
            LuaScriptGuideController:getInstance():addUI("ArtifactMain_INF_2", node)
        end
        local nActiveState = self.ui["m_nActiveState"..info.index]
        if info.orgState == self.crownManager.crownState_active then
            hasActiveCrown = true
        end
        if info.orgState == self.crownManager.crownState_notHave then
            local baseData = CCCommonUtilsForLua:getPropDictByIdGroup("imperial_crown_base", info.crownId)
            if baseData.unlok_desc and baseData.unlok_desc ~= "" then
                self.ui["m_btnCrownLabel"..info.index]:setString(getLang(baseData.unlok_desc, baseData.unlok_value))
            else
                self.ui["m_btnCrownLabel"..info.index]:setString(info.crowState)
            end
        else
            self.ui["m_btnCrownLabel"..info.index]:setString(info.crowState)
        end
        if tblNewPositions[k] then 
            node:setPosition(tblNewPositions[k].x, tblNewPositions[k].y)
        end
        local btnVisible = not self.dominionLock and info.orgState ~= self.crownManager.crownState_active
        btn:setVisible(btnVisible)
        self.ui["m_btnCrownLabel"..info.index]:setVisible(btnVisible)
        nActiveState:setVisible(info.orgState == self.crownManager.crownState_active)

        if self.activeCrownId == info.crownId then
            self.crownNodes[info.index]:initActiveSp(0)--激活ani
            self:playDominionTitleEfc(true)
            self.activeCrownId = nil
        end
    end

    local maxCrownCount = 5
    for k=#sourceData+1, maxCrownCount do 
        local node = self.ui["m_crownNode"..k]
        if node then 
            node:setVisible(false)
        end
    end

    self:updateActiveEff(self.dominionState ~= self.crownManager.DominionType.LOCK)

    -- attribute
    self.ui.m_propUnlockTip:setVisible(self.dominionLock)
    self.ui.m_nodeTotalBuf:removeAllChildren()
    local tblAllDesValues = {}
    local tblAllDesValueTails = {}
    if self.dominionLock then
        tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffectMax(nil,nil,tonumber(self.dominionCfgIndex))
    else
        tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffect(nil,nil,tonumber(self.dominionCfgIndex))
    end
    -- dump(tblAllDesValues, "tblAllDesValues")
    -- dump(tblAllDesValueTails, "tblAllDesValueTails")
    if sizen(tblAllDesValues) > 0 then 
        tblAllDesValues = self.crownManager.sortTblAllDesValues(self.dominionCfgIndex, tblAllDesValues)
        local node = cc.Node:create()
        local curY = 0
        for k,v in pairs(tblAllDesValues) do 
            local des = v.desc
            local val = v.value
            local msg1 = cc.Label:createWithSystemFont(getLang(des), "Helvetica", 20, cc.size(0,0))
            msg1:setColor(cc.c3b(147, 147, 147))
            msg1:setAnchorPoint(cc.p(0, 0))
            msg1:setDimensions(400, 0)
            msg1:setPosition(ccp(0, curY))
            node:addChild(msg1)

            local tail = tblAllDesValueTails[des] or ""
            local msg2 = cc.Label:createWithSystemFont(string.format("%.1f",val)..tail, "Helvetica", 20, cc.size(0,0))
            msg2:setColor(cc.c3b(135, 209, 99))
            msg2:setAnchorPoint(cc.p(1, 0))
            msg2:setDimensions(0, 0)
            msg2:setPosition(ccp(520, curY))
            node:addChild(msg2)
            curY = curY+msg1:getContentSize().height
        end
        node:setContentSize(cc.size(600, curY+10))
        node:setAnchorPoint(0.5, 1)
        if curY >= 50 then 
            local size = self:getContentSize()
            size.height = size.height+(curY+200)
            self:setContentSize(size)
        end

        local scrollViewOffSetY = self.dominionLock and -70 or -35
        local scrollView = cc.ScrollView:create()
        local viewSize = self.ui.m_pScale9SpriteBg:getContentSize()--m_pScale9SpriteBg 780
        viewSize.height = viewSize.height - 90
        scrollView:setViewSize(viewSize)
        scrollView:setAnchorPoint(0.5,1)
        scrollView:setPosition(CCPoint(50,scrollViewOffSetY))
        scrollView:ignoreAnchorPointForPosition(false)
        scrollView:setDirection(1)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        scrollView:addChild(node)
        self.ui.m_nodeTotalBuf:addChild(scrollView)
        local contentSize = node:getContentSize()
        scrollView:setContentSize(contentSize)
        scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
        if viewSize.height > contentSize.height then
            scrollView:setTouchEnabled(false)
        end
        self.ui.m_nodeTotalBuf:addChild(scrollView)
    end
    self.tblRestoreInfo = nil
end

function CrownTopViewCell2023:onEnter()
    self.touchLayer:setTouchEnabled(true)
    self:updateView()
    registerScriptObserver(self, self.crownActiveBack, "crown.active") 
    registerScriptObserver(self, self.onDoNextViewAni, "MSG_CrownNew2doNextViewAni") 
    registerScriptObserver(self, self.updateView, self.crownManager.msg_unlockCrownCommand) 
    registerScriptObserver(self, self.updateView, "CrownResonateView:refreshView") 
    registerScriptObserver(self, self.updateView, self.crownManager.msg_unlockDominionCommand) 

end

function CrownTopViewCell2023:onExit()
    self.touchLayer:setTouchEnabled(false)
    unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, "MSG_CrownNew2doNextViewAni")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    unregisterScriptObserver(self, "CrownResonateView:refreshView") 
    unregisterScriptObserver(self, self.crownManager.msg_unlockDominionCommand)
end

function CrownTopViewCell2023:doBackViewAni()
    dump("CrownTopViewCell2023:doBackViewAni+++")
    local move1 = cc.MoveTo:create(0.5, self.tblRestoreInfo.nodeCircleFromPos)
    local scaleTo1 = cc.ScaleTo:create(0.5, 1, 1)
    local spawn = cc.Spawn:create(move1,scaleTo1)
    local function callback( ... )
        self.ui.m_nodeBgPar1:setVisible(true)
        fadeInAllNodes(self.ui.m_dominion, 0.5)
        self.ui.m_lockBtn:setVisible(self.dominionLock)
        local resonateShow = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance") and not self.dominionLock
        self.ui.m_resonateBtn:setVisible(resonateShow)
    end 
    local seq = cc.Sequence:create(spawn, cc.CallFunc:create(callback))
    self.ui.m_nodeBgCircle:runAction(seq)

    for k=1, 5 do 
        local node = self.ui["m_crownNode"..k]
        local btn = self.ui["m_btnCrown"..k]
        local picNode = self.ui["m_nodePic"..k]
        if node then 
            if node == self.tblRestoreInfo.crownNode then 
                node:stopAllActions()
                local move1 = cc.MoveTo:create(0.5, self.tblRestoreInfo.crownFromPos)
                node:runAction(move1)
            else
                fadeInAllNodes(node, 1.0)
            end
        end
    end
    fadeInAllNodes(self.ui.m_nodeBottomMain, 0.5)
    fadeInAllNodes(self.ui.m_pScale9SpriteBg, 0.5)
    self.ui.m_pageNode:setVisible(true)
end

function CrownTopViewCell2023:doNextViewAni(indexBtn)
    dump(indexBtn, "CrownTopViewCell2023:doNextViewAni+++")
    self.tblRestoreInfo = {}
    self.tblRestoreInfo.nodeCircleFromPos = cc.p(self.ui.m_nodeBgCircle:getPositionX(),self.ui.m_nodeBgCircle:getPositionY())
    local toPosx = self.ui.m_nodeCirclePos2:getPositionX()
    local toPosy = self.ui.m_nodeCirclePos2:getPositionY()
    local toPos = cc.p(toPosx, toPosy)
    local move1 = cc.MoveTo:create(0.5, toPos)
    local scaleTo1 = cc.ScaleTo:create(0.5, 0.5, 0.5)
    local spawn = cc.Spawn:create(move1,scaleTo1)

    local function callback( ... )
        self.crownManager.isFirstTimeOpenCrownMainView = true
        local view = Drequire("game.crown.CrownMainViewEx2023"):create(indexBtn, self.dominionCfgIndex)
        PopupViewController:addPopupInView(view)
    end 
    local seq = cc.Sequence:create(spawn, cc.CallFunc:create(callback))
    self.ui.m_nodeBgCircle:runAction(seq)
    self.ui.m_nodeBgPar1:setVisible(false)

    for k=1, 5 do 
        local node = self.ui["m_crownNode"..k]
        local btn = self.ui["m_btnCrown"..k]
        local picNode = self.ui["m_nodePic"..k]
        if node then 
            if k == indexBtn then 
                local move1 = cc.MoveTo:create(0.5, toPos)
                self.tblRestoreInfo.crownFromPos = ccp(node:getPositionX(), node:getPositionY())
                node:runAction(move1)
                self.tblRestoreInfo.crownNode = node
            else
                fadeOutAllNodes(node, 0)
                node:setVisible(false)
            end
        end
    end
    fadeOutAllNodes(self.ui.m_nodeBottomMain, 0.5)
    fadeOutAllNodes(self.ui.m_pScale9SpriteBg, 0.5)

    self.ui.m_resonateBtn:setVisible(false)
    self.ui.m_lockBtn:setVisible(false)
    self.ui.m_pageNode:setVisible(false)
    self:updateActiveEff(false)
    fadeOutAllNodes(self.ui.m_dominion, 0.5)
end

function CrownTopViewCell2023:updateDominion(dominionCfgIndex)
    local curDominionCfg = self.crownManager.dominionIndexMap[dominionCfgIndex]
    self.curDominionCfg = curDominionCfg
    local dominionId = curDominionCfg.id
    local state = self.crownManager.getDominionState(dominionId)
    self.dominionId = dominionId
    self.dominionState = state
    local isLock = state == self.crownManager.DominionType.LOCK
    self.dominionLock = isLock

    -- 神域bg
    local picBgName = state == self.crownManager.DominionType.MAIN and "ICF_shenqi_shenqiiconBG0.png" or "ICF_shenqi_shenqiiconBG1.png" 
    local picBgFrame = CCLoadSprite:call("getSF", picBgName)
    if picBgFrame then
        self.ui.m_syIconBg:setSpriteFrame(picBgFrame)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_syIconBg, isLock)
    end
    -- 神域图标
    local picName = dominionId.."_dominion_icon.png"--54096802_dominion_icon.png
    local picFrame = CCLoadSprite:call("getSF", picName)
    if picFrame then
        self.ui.m_syIconSpr:setSpriteFrame(picFrame)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_syIconSpr, isLock)
    end
    -- 神域标识
    local dominionStatePicName = self.crownManager.getDominionStatePic(state)
    local syStateFrame = CCLoadSprite:call("getSF", dominionStatePicName) 
    if syStateFrame then
        self.ui.m_syStateIcon:setSpriteFrame(syStateFrame)
    end
    self.ui.m_syStateIcon:setVisible(not isLock) -- 主/副
    self.ui.m_syName:setString(getLang(curDominionCfg.name))

    -- 神域锁定状态
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_lockSpr, isLock)
    self.ui.m_lockBtn:setEnabled(isLock)
    self.ui.m_lockBtn:setVisible(isLock)
    self:setBgCircle(isLock)

    local scale1 = cc.ScaleTo:create(0.5,1.11)
    local scale2 = cc.ScaleTo:create(0.5,1)    
    local action = cc.RepeatForever:create(cc.Sequence:create(scale1,scale2))
    if isLock then
        self.ui.m_lockBtn:runAction(action)
    end
    -- 共鸣
    local resonateShow = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance") and not isLock
    if resonateShow then
        self.ui.m_resonateSpr:runAction(action)
    end
    self.ui.m_resonateBtn:setVisible(resonateShow)
end

-- 神域激活动画
function CrownTopViewCell2023:playDominionTitleEfc(isDominion)
    local aniName = isDominion and "zsyicon_activate" or "icon_activate"
    local animationObj = self.crownManager.addCrownEff(aniName,self.ui.m_sySp)
    if animationObj then
        animationObj:setAnimation(0, "animation", false)
    end
end

function CrownTopViewCell2023:setBgCircle(isGray)
    for index = 1, 5 do
        CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_circle"..index], isGray)
    end
end

function CrownTopViewCell2023:onDoNextViewAni(dict)
    if dict then 
        local data = dictToLuaTable(dict)
        if data.crownIndex then 
            self:doNextViewAni(data.crownIndex)
        end
    end
end

function CrownTopViewCell2023:doBtnClick(index)
    -- Dprint('doBtnClick index', index)
    for k, crown in pairs(self.sourceData) do 
        -- dump(crown, "doBtnClick crown")
        if crown.index == index then 
            -- Dprint('doBtnClick crown.orgState', crown.orgState)
            if crown.orgState == self.crownManager.crownState_notActive then 
                local params = {}
                params.crownId = crown.crownId
                params.dominionIndex = self.dominionCfgIndex
                local view = Drequire("game.crown.CrownActiveAckView"):create(params)
                if view then
                    PopupViewController:addPopupView(view)
                end
            elseif crown.orgState == self.crownManager.crownState_notHave then 
                -- 未到解锁等级/未获取 
            else
                self:doNextViewAni(index)
            end
            break
        end
    end
end 

function CrownTopViewCell2023:onCrownBtnClicked(pSender, event)
	local tag = pSender:getTag()
	self:doBtnClick(tag)
end

function CrownTopViewCell2023:onClickResonateBtn()
    local view = Drequire("game.crown.CrownResonateView"):create(self.dominionCfgIndex)
    PopupViewController:addPopupView(view)
end

function CrownTopViewCell2023:onClickUnlockDomainBtn()
    if not self.curDominionCfg then return end
    local params = {dominionId = self.dominionId, dominionIndex = self.dominionCfgIndex}
    local view = Drequire("game.crown.CrownDomainUnlockView"):create(params)
    PopupViewController:addPopupView(view)
end

function CrownTopViewCell2023:initScrollView()
    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)

	self.scrollView = cc.ScrollView:create()
    local size = self.ui.m_listNode:getContentSize()
	self.scrollView:setViewSize(self.ui.m_listNode:getContentSize())
	self.ui.m_listNode:addChild(self.scrollView)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setContentSize(self.ui.m_listNode:getContentSize())
	self.scrollView:setDelegate()
	self.scrollView:setPosition(cc.p(0, 0))
	self.scrollView:setAnchorPoint(cc.p(0, 0))
end

function CrownTopViewCell2023:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return false
	end
	return true
end

function CrownTopViewCell2023:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return 
	end
	local angle = math.atan2(y - self.startTouchPt.y, x - self.startTouchPt.x) / math.pi * 180
	if angle > -150 and angle < -30 then
		return
	end
	if angle > 30 and angle < 150 then
		return
	end
	if os.time() - self.startTime > 1 then
		return
	end
	local winsize = getWinSize()
	if math.abs(x - self.startTouchPt.x) < winsize.width * 0.2 then
		return
	end
	if x - self.startTouchPt.x > 0 then
		self:changePage(false)
	else
		self:changePage(true)
	end
end

function CrownTopViewCell2023:changePage( be_plus )
	if self.dominionMaxPage == 1 then 
		return
	end

	if be_plus == true then
		if self.curPageIdx >= self.dominionMaxPage then 
			return
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx + 1
	else
		if self.curPageIdx <= 1 then
		 	return 
		end
		self.prePageIdx = self.curPageIdx
		self.curPageIdx = self.curPageIdx - 1
	end
	self:refreshView()
end
function CrownTopViewCell2023:refreshView()
	self:refreshPageView()
	self:refreshPageNode()
end
function CrownTopViewCell2023:refreshPageView(  )
	if self.prePageIdx ~= self.curPageIdx then
		local dis = -640
		if self.curPageIdx < self.prePageIdx then
			dis = 640
		end
		local posy = self.ui.m_listNode:getPositionY()
		local move1 = cc.MoveTo:create(0.1, cc.p(dis, posy))

		local fun1 = function (  )
			self.ui.m_listNode:setPositionX(-dis)
			self:refreshScrollView()
		end
		local callFun1 = cc.CallFunc:create(fun1)
		local move2 = cc.MoveTo:create(0.1, cc.p(0, posy))

		local fun2 = function (  )
			self.ui.m_listNode:setPositionX(0)
			self.prePageIdx = self.curPageIdx
		end
		local callFun2 = cc.CallFunc:create(fun2)

		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:runAction(cc.Sequence:create(move1, callFun1, move2, callFun2))
	else
		self.ui.m_listNode:stopAllActions()
		self.ui.m_listNode:setPositionX(0)
		self:refreshScrollView()
	end
end

function CrownTopViewCell2023:refreshScrollView(  )
    self:updateView()
end

function CrownTopViewCell2023:onLeftBtnClick()
    if self.curPageIdx > 1 then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx - 1
        self:refreshView()
    end
end

function CrownTopViewCell2023:onRightBtnClick()
	if self.curPageIdx < self.dominionMaxPage then 
		self.prePageIdx = self.curPageIdx
        self.curPageIdx = self.curPageIdx + 1
        self:refreshView()
    end
end

function CrownTopViewCell2023:initPageNode()
	self.ui.m_pageNode:removeAllChildren()
    if self.dominionMaxPage <= 1 then return end
	self.pointArr = {}
	local basePosX = 35
	local firstPosX = - (self.dominionMaxPage - 1)/2 * basePosX
	for i=1, self.dominionMaxPage do 
		local pointSpr1 = CCLoadSprite:createSprite("ICF_shenqi_shengjiBG.png") 
		local pointSpr2 = CCLoadSprite:createSprite("ICF_icon_001.png") --ICF_shenqi_shengjidianliang
        local pos1OffsetX = 8
        local pos1OffsetY = -10
        pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX + pos1OffsetX, pos1OffsetY))
		self.ui.m_pageNode:addChild(pointSpr1)
		self.ui.m_pageNode:addChild(pointSpr2)
		local data = {p1 = pointSpr1, p2 = pointSpr2}
		table.insert(self.pointArr, #self.pointArr+1, data)
	end
	self:refreshPageNode()
end

function CrownTopViewCell2023:refreshPageNode()
	for i=1, #self.pointArr do
        self.pointArr[i].p2:setVisible(self.curPageIdx == i)
	end
end

-- 神器激活的闪光特效[主/副神域显示]
function CrownTopViewCell2023:updateActiveEff(hasActiveCrown)--圆圈蓝
    self.ui.m_nodeBgSp:setVisible(hasActiveCrown)
    if not hasActiveCrown then return end
    if not self.activeCenterCircleEff then
        self.activeCenterCircleEff = self.crownManager.addCrownEff("sy_guanghuan",self.ui.m_nodeBgSp)
    end
    if self.activeCenterCircleEff then
        self.activeCenterCircleEff:setAnimation(0, "animation", true)
    end
end

function CrownTopViewCell2023:crownActiveBack(params) 
    local crownId = params:getCString()
    self.activeCrownId = crownId
    self.sortDominionList = self.crownManager.getSortDominionList()
    self.curPageIdx = 1
    self:refreshPageNode()
    self:updateView()
end

return CrownTopViewCell2023