--  一键换装 - 神器
local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailCrownView_v2023 = class("QuickEquipmentDetailCrownView_v2023", cc.Layer)
local QuickEquipmentDetailCrownCell_v2020 = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownCell_v2020")

function QuickEquipmentDetailCrownView_v2023:create(params)
    local ret = QuickEquipmentDetailCrownView_v2023.new()
    Drequire("game.QuickEquipment_v2023.QuickEquipmentDetailCrownView_v2023_ui"):create(ret, 0, cc.size(params.viewSize.width, params.viewSize.height-40))
    if ret:initView(params) then
        return ret
    end
end

function QuickEquipmentDetailCrownView_v2023:initData()
    self.m_settingCrown = QuickEquipmentController_v2020.getInstance():getSettingCrownId()
    self.m_selectCrown = self.m_settingCrown
    -- Dprint('m_settingCrown:', self.m_settingCrown, "self.m_selectCrown:", self.m_selectCrown)
    self.sortDominionList = self:getSortDominionList(self.m_selectCrown)
end

function QuickEquipmentDetailCrownView_v2023:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "imperial_crown_face")
    self.crownManager = require("game.crown.CrownManager")
    self.dominionMaxPage = self.crownManager.getDominionMaxPage()
    self.curPageIdx = 1
	self.prePageIdx = self.curPageIdx
    self.crownNodes = {}
    self:initData()

    self.saveBtn = params.saveBtn
    self:setPositionY(params.viewSize.height-40)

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

    self.ui.m_propLabel:setString(getLang("5600225"))
    -- self.ui.m_propLabelL:setString(getLang("5600225"))
    -- self.ui.m_propLabelR:setString(getLang("5600231"))

    self:initScrollView()
    self:initPageNode()
    -- self:initParticles()

    self.m_isFreyrShipOpen = CCCommonUtilsForLua:isFunOpenByKey("FreyrShipOpen")
    self.ui.m_crownNode4:setVisible(self.m_isFreyrShipOpen)
    if self.m_isFreyrShipOpen then
        self.ui.m_crownNode2:setPosition(cc.p(-225, -310))
        self.ui.m_crownNode3:setPosition(cc.p(225, -310))
    else
        self.ui.m_crownNode2:setPosition(cc.p(-180, -150))
        self.ui.m_crownNode3:setPosition(cc.p(180, -150))
    end
    return true
end

function QuickEquipmentDetailCrownView_v2023:initScrollView()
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

function QuickEquipmentDetailCrownView_v2023:initParticles( )
    --粒子效果
    local tblParticle = {
            {"m_nodeBgPar1","shenqi_3",0,0},
            {"m_nodeBgPar1","shenqi_4",0,0},
            {"m_nodeBgPar1","shenqi_5",0,0}
        }
    self.ui["m_nodeBgPar1"]:removeAllChildren()
    
    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticle", parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)
            particle:setContentSize(99999,99999)
            particle:setPosition(parInfo[3],parInfo[4])
        end
    end
end

function QuickEquipmentDetailCrownView_v2023:onShow()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailCrownView_v2023:checkChanged()
    if self.m_selectCrown == self.m_settingCrown then
        return false
    end
    return true
end

function QuickEquipmentDetailCrownView_v2023:refreshView()
    self:initData()
    self:updateView()
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailCrownView_v2023:reset()
    self.curPageIdx = 1
    self:refreshPageNode()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailCrownView_v2023:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveCrownData(self.m_selectCrown)
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailCrownView_v2023:updateView()
    if self.tblRestoreInfo then 
        self:doBackViewAni() 
    end
    local dominionCfgIndex = "1"
    if not table.isNilOrEmpty(self.sortDominionList) then
        dominionCfgIndex = self.sortDominionList[self.curPageIdx].index
    end
    self.dominionCfgIndex = dominionCfgIndex
    local hasActiveCrown = false
    local sourceData = self.crownManager.getCrownSamllCellData2023(2, tonumber(dominionCfgIndex))
    self.sourceData = sourceData
    -- dump(sourceData, "QuickEquipmentDetailCrownView_v2023:updateView+++",10)
    -- 神域
    self:updateDominion(dominionCfgIndex)

    local tblNewPositions = {}
    local crownCount = #self.sourceData
    if crownCount == 2 and not self.tblRestoreInfo then 
        tblNewPositions[1]={x=-180, y=-280} 
        tblNewPositions[2]={x=180, y=-280}
    end

    for k,info in pairs(self.sourceData) do 
        local node = self.ui["m_crownNode"..info.index]
        if not node then
            break
        end
        local picNode = self.ui["m_nodePic"..info.index]
        if not self.crownNodes[info.index] then
            local smallCell = QuickEquipmentDetailCrownCell_v2020:create(function(toBeActivedCrownId)
                self:refreshProperty(toBeActivedCrownId)
            end)
            smallCell:ignoreAnchorPointForPosition(false)
            smallCell:setAnchorPoint(0.5, 0.5)
            -- smallCell:setTag(10000)
            picNode:addChild(smallCell)
            self.crownNodes[info.index] = smallCell
		end
        local rStr = self:getResonanceStr(info)
		self.crownNodes[info.index]:refreshCell(info, self.m_selectCrown, rStr)
    
        local btn = self.ui["m_btnCrown"..info.index]
        local btnImg = (info.orgState ~= self.crownManager.crownState_notHave) and "Common666_butten_lv_xiao2.png" or "Common666_butten_cheng_xiao2.png"
        CCCommonUtilsForLua:call("setButtonSprite", btn, btnImg) 
        
        if info.crownId == self.m_selectCrown then
            hasActiveCrown = true
        end
        if tblNewPositions[k] then 
            node:setPosition(tblNewPositions[k].x, tblNewPositions[k].y)
        end
        local btnVisible = info.crownId ~= self.m_selectCrown and not self.dominionLock
        btn:setVisible(btnVisible)
        local str = info.crownId == self.m_selectCrown and "5600221" or "5600222"
        self.ui["m_btnCrownLabel"..info.index]:setString(getLang(str))
        self.ui["m_btnCrownLabel"..info.index]:setVisible(btnVisible)--mark 看等级不到
        local nActiveState = self.ui["m_nActiveState"..info.index]
        nActiveState:setVisible(info.crownId == self.m_selectCrown)
    end

    local maxCrownCount = 5
    for k = #self.sourceData+1, maxCrownCount do 
        local node = self.ui["m_crownNode"..k]
        if node then 
            node:setVisible(false)
        end
    end
    self:updateActiveEff(self.curDominionState ~= self.crownManager.DominionType.LOCK)

    self:refreshProperty()
    self.tblRestoreInfo = nil
end

function QuickEquipmentDetailCrownView_v2023:refreshProperty(toBeActivedCrownId)
    -- Dprint('qe2023 self.dominionCfgIndex:', self.dominionCfgIndex)
    local curActCrownId = toBeActivedCrownId and self.crownManager.getCurrentActiveCrownId() or nil
    local tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffect(curActCrownId, toBeActivedCrownId, tonumber(self.dominionCfgIndex))
    if sizen(tblAllDesValues) > 0 then 
        local data = {}
        for des, val in pairs(tblAllDesValues) do
            local tail = tblAllDesValueTails[des] or ""
            table.insert(data, {
                des = getLang(des),
                value = string.format("%.1f",val)..tail,
            })
        end
        self.ui:setTableViewDataSource("m_tableView", tableReverse(data))
    end
end

function QuickEquipmentDetailCrownView_v2023:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	self.startTime = os.time()
	if isTouchInside(self.ui.m_listNode, x, y) == false then
		return false
	end
	return true
end

function QuickEquipmentDetailCrownView_v2023:onTouchEnded( x, y )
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

function QuickEquipmentDetailCrownView_v2023:onEnter()
    self.touchLayer:setTouchEnabled(true)
    self:updateView()
    registerScriptObserver(self, self.updateView, "crown.active") 
    registerScriptObserver(self, self.updateView, self.crownManager.msg_unlockCrownCommand) 
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailCrownView_v2023:onExit()
    self.touchLayer:setTouchEnabled(false)
    unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailCrownView_v2023:doBackViewAni()
    local move1 = cc.MoveTo:create(0.5, self.tblRestoreInfo.nodeCircleFromPos)
    local scaleTo1 = cc.ScaleTo:create(0.5, 1, 1)
    local spawn = cc.Spawn:create(move1,scaleTo1)
    local function callback( ... )
        self.ui.m_nodeBgPar1:setVisible(true)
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
end

function QuickEquipmentDetailCrownView_v2023:onSelectCrown(selectCrown)
    if selectCrown == self.m_selectCrown then
        return
    end

    self.m_selectCrown = selectCrown
    self.sortDominionList = self:getSortDominionList(self.m_selectCrown)
    self.curPageIdx = 1
    self:refreshPageNode()
    self:updateView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailCrownView_v2023:doBtnClick(index)
    for k, crown in pairs(self.sourceData) do 
        if crown.index == index then 
            if crown.crownId ~= self.m_selectCrown then 
                local params = {
                    crownId = crown.crownId,
                    dominionIndex = self.dominionCfgIndex,
                    callback = function(selectCrown)
                        self:onSelectCrown(selectCrown)
                    end
                }
                local view = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownActiveView_v2020"):create(params)
                if view then
                    PopupViewController:addPopupView(view)
                end
            elseif crown.orgState == self.crownManager.crownState_notHave then 
                -- local view = Drequire("game.crown.CrownUnlockView"):create(crown)
                -- self.crownManager.unlockFrom=1
                -- PopupViewController:addPopupView(view)
            else
                -- self:doNextViewAni(index)
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("130088")) -- 130088=已激活
            end
            break
        end
    end
end 

function QuickEquipmentDetailCrownView_v2023:onCrownBtnClicked(pSender, event)
	local tag = pSender:getTag()
	self:doBtnClick(tag)
end

function QuickEquipmentDetailCrownView_v2023:getResonanceStr(info)
    local str = ""
    local averageResonance = self.crownManager.getAverageResonance(self.dominionCfgIndex)
    if CCCommonUtilsForLua:isFunOpenByKey("crown_resonance") then
        str = averageResonance .. "%"
    else
        str = info.crowStatePercent
    end
    if info.crownId == self.m_selectCrown then
        str = "100%" 
    end
    if self.curDominionState == self.crownManager.DominionType.UNLOCK then
        local activeRateNum = tonumber(self.curDominionCfg.vice_dominion)
        str = string.format("%.2f%%", atoi(averageResonance * (activeRateNum/100)))
    end
    Dprint("str:", str, "info.crownId:", info.crownId, "self.m_selectCrown:", self.m_selectCrown)
    return str
end

function QuickEquipmentDetailCrownView_v2023:updateDominion(dominionCfgIndex)
    local curDominionCfg = self.crownManager.dominionIndexMap[dominionCfgIndex]
    self.curDominionCfg = curDominionCfg
    local dominionId = curDominionCfg.id
    local orgState = self.crownManager.getDominionState(dominionId)
    local isLock = orgState == self.crownManager.DominionType.LOCK
    self.dominionLock = isLock
    self.dominionId = dominionId
    local state = (tonumber(orgState)>=3) and self.crownManager.DominionType.UNLOCK or orgState
    local hasActiveCrown = false
    for k,info in pairs(self.sourceData) do 
        if info.crownId == self.m_selectCrown then
            hasActiveCrown = true
        end
    end
    if hasActiveCrown then
        state = self.crownManager.DominionType.MAIN 
    end
    Dprint('QuickEquipmentDetailCrownView_v2023 state:', state)
    self.curDominionState = state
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
        -- CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_syIconSpr, 50, true)
    end
    -- 神域标识
    local dominionStatePicName = self.crownManager.getDominionStatePic(state)
    local syStateFrame = CCLoadSprite:call("getSF", dominionStatePicName) 
    if syStateFrame then
        self.ui.m_syStateIcon:setSpriteFrame(syStateFrame)
    end
    local showSyIcon = (state ~= self.crownManager.DominionType.LOCK)
    self.ui.m_syStateIcon:setVisible(showSyIcon) -- 主/副
    self.ui.m_syName:setString(getLang(curDominionCfg.name))
    -- 神域锁定状态
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_lockSpr, isLock)
    self.ui.m_lockBtn:setEnabled(false)
    self.ui.m_lockBtn:setVisible(isLock)
    self:setBgCircle(isLock)
    local scale1 = cc.ScaleTo:create(0.5,1.11)
    local scale2 = cc.ScaleTo:create(0.5,1)    
    local action = cc.RepeatForever:create(cc.Sequence:create(scale1,scale2))
    if isLock then
        self.ui.m_lockBtn:runAction(action)
    end
    local resonateShow = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance") and not isLock
    if resonateShow then
        self.ui.m_resonateSpr:runAction(action)
    end
    self.ui.m_resonateBtn:setVisible(resonateShow)
    self.ui.m_resonateBtn:setEnabled(false)
end

function QuickEquipmentDetailCrownView_v2023:setBgCircle(isGray)
    for index = 1, 5 do
        CCCommonUtilsForLua:call("setSpriteGray", self.ui["m_circle"..index], isGray)
    end
end

function QuickEquipmentDetailCrownView_v2023:changePage( be_plus )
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
	self:refreshChangePage()
end
function QuickEquipmentDetailCrownView_v2023:refreshChangePage()
	self:refreshPageView()
	self:refreshPageNode()
end
function QuickEquipmentDetailCrownView_v2023:refreshPageView(  )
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

function QuickEquipmentDetailCrownView_v2023:refreshScrollView(  )
    self:updateView()
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailCrownView_v2023:initPageNode()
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

function QuickEquipmentDetailCrownView_v2023:refreshPageNode()
	for i=1, #self.pointArr do
        self.pointArr[i].p2:setVisible(self.curPageIdx == i)
	end
end

-- 神器激活的闪光特效
function QuickEquipmentDetailCrownView_v2023:updateActiveEff(hasActiveCrown)--圆圈蓝
    self.ui.m_nodeBgSp:setVisible(hasActiveCrown)
    if not hasActiveCrown then return end
    if not self.activeCenterCircleEff then
        self.activeCenterCircleEff = self.crownManager.addCrownEff("sy_guanghuan",self.ui.m_nodeBgSp)
    end
    if self.activeCenterCircleEff then
        self.activeCenterCircleEff:setAnimation(0, "animation", true)
    end
end

function QuickEquipmentDetailCrownView_v2023:getSortDominionList(m_selectCrown)
    
    local tbl = {}
    local pageIdx = "-1"
    if m_selectCrown then
        local dCfg = self.crownManager.getDominionDataByCrownId(m_selectCrown)
        if not table.isNilOrEmpty(dCfg) then
            pageIdx = dCfg.index
        end
    end
    -- Dprint("m_selectCrown:", m_selectCrown,"pageIdx:", pageIdx)
    local activeDominiData = {}
    for k,v in pairs(self.crownManager.domini_list) do
        if v.index ~= pageIdx then
            tbl[k] = v
        else
            activeDominiData = v
        end
    end
    table.sort(tbl, function (a, b)
        return tonumber(a.index) < tonumber(b.index)
    end)
    if pageIdx ~= "-1" then
        table.insert(tbl,1,activeDominiData)
    end
    -- dump(tbl, "QuickEquipmentDetailCrownView_v2023 getSortDominionList tbl")
    return tbl
end

return QuickEquipmentDetailCrownView_v2023
