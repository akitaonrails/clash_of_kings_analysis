local KingRightsView = class("KingRightsView", function() return PopupBaseView:create() end)
KingRightsView.__index = KingRightsView

KingRightServerId = tostring(GlobalData:comFunc("getPlayerInfo",0):getProperty("selfServerId"))

local curTab,curSubTab,rootPath = 0,1,""

function KingRightsView:create(param)
    local view = KingRightsView.new()
    Drequire("game.kingrights.KingRightsLuaView_ui"):create(view, 0)
    if view:initView(param) == false then
        return nil
    end
    return view
end

function KingRightsView:initView(param)
    if self:init(true, 0) == false then
		Dprint("KingRightsView init error")
    	return false
    end
	if FunOpenController:isUnlock("fun_kingHall", true) == false then
		return false
	end
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.kingRightData = self.ctrl:getKingRightsData()

    CCLoadSprite:call("loadDynamicResourceByName", "Kingrights_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
    loadCommonResource(4, true)
    loadCommonResource(208, true)
    loadCommonResource(307, true)

    self.m_param = param
    self.fromViewKey = "fightforthrone"--param and param.fromViewKey or ""
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
    curTab = 0
    curSubTab = 1
    self.showData = {}
    
    self:setHDPanelFlag(true)
    local path = cc.FileUtils:getInstance():getWritablePath() .. "lua"
    local strPath = string.format(path)
    rootPath = strPath .. "/kingrights"

    self.isPad = CCCommonUtilsForLua:call('isIosAndroidPad') 
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    self.tabNode = {self.ui.m_NodeHall,self.ui.m_NodeInternal,self.ui.m_NodeMillitary,self.ui.m_NodeDiplomacy}
    if self.fromViewKey == "fightforthrone" then
        self.tabNode = {self.ui.m_NodeHall,self.ui.m_NodeInternal,self.ui.m_NodeKingdomRes,self.ui.m_NodeManage}
    end
    self.internalButtons = {self.ui.m_btnInternal1,self.ui.m_btnInternal2,self.ui.m_btnInternal3,self.ui.m_btnInternal4}
    self:initBgNode()
    --tab1
    self:initEditBox()
    self.ui.m_lblKingdom3:setString(getLang("146005"))
    self.ui.m_lblKingdom4:setString(getLang("146006"))
    local selfServerId = GlobalData:comFunc("getPlayerInfo", 0):getProperty("selfServerId")
    local officer = GlobalData:comFunc("getPlayerInfo", 0):getProperty("officer")
    if officer == "216000" or tonumber(KingRightServerId) == selfServerId then
        self.ui.m_btnDonate:setVisible(true)
        self.ui.m_btnDestroy:setVisible(true)
        self.ui.m_lblKingdom3:setVisible(true)
        self.ui.m_lblKingdom6:setVisible(true)
    else
        self.ui.m_btnDonate:setVisible(false)
        self.ui.m_btnDestroy:setVisible(false)
        self.ui.m_lblKingdom3:setVisible(false)
        self.ui.m_lblKingdom6:setVisible(false)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDonate,getLang("146007"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDestroy,getLang("146008"))
    self:addParticles()
    --tab2
    self.ui.m_lblInternal1:setString(getLang("146006"))
    self.ui.m_lblInternal3:setString(getLang("146312"))
    self.ui.m_lblInternal4:setString(getLang("146020"))

    self:initBottomBtns()
    self:onClickTab(1)
    
    return true
end

function KingRightsView:initBgNode()
    local newBgHeight = self.ui.m_buildBG:getContentSize().height
    local BGcount = (newBgHeight - 80) / 100 + 2
    for i = 1,BGcount do
        local pic = CCLoadSprite:call('createSprite', 'technology_09.png')
        pic:setAnchorPoint(ccp(0, 0))
        self.ui.m_NodeBG:addChild(pic)
        pic:setPositionY(-i * 100)
        if self.isPad then
            pic:setScaleX(2.4)
        end
    end
end

function KingRightsView:initBottomBtns()
    for i=1,4 do
        local lblStr = self:getCurPageTitle(i)
        local node1 = self.ui.m_nodeBtnShow:getChildByTag(i)
        if node1 ~= nil then
            local lbl1 = node1:getChildByTag(1)
            if lbl1 ~= nil then
                lbl1:setString(lblStr)
            end
        end

        local node2 = self.ui.m_nodeBtnHide:getChildByTag(i)
        if node2 ~= nil then
            local lbl2 = node2:getChildByTag(1)
            if lbl2 ~= nil then
                lbl2:setString(lblStr)
            end

            local lock,lockTip = self:checkBtnIsLock(i)
            if lock then
                local lockSpr = CCLoadSprite:createSprite("Lock.png")
                lockSpr:setScale(0.6)
                lockSpr:setPosition(CCPoint(65, 70))
                node2:addChild(lockSpr)
            end
        end
    end
end

function KingRightsView:initEditBox()
    local kingmsgTitle = getLang("146004")
    local officer = GlobalData:comFunc("getPlayerInfo", 0):getProperty("officer")
    if officer == "216000" then  -- is king
        local function editBoxTextEventHandle(_, strEventName, pSender)
            local edit = pSender
            local strFmt 
            if strEventName == "began" then
                self.ui.m_lblKingdom5:setVisible(false)
                local kmsg = self.kingRightData.kmsg or ""
                edit:setText(kmsg)
            elseif strEventName == "ended" then
            elseif strEventName == "return" then
                local msgString = edit:getText()
                self.ui.m_lblKingdom5:setString(msgString)
                edit:setText("")
                self.ui.m_lblKingdom5:setVisible(true)
                self.ctrl:reqSetMsg(msgString)
            elseif strEventName == "changed" then
            end
        end
        self.ui.m_hallMsgBG:setVisible(false)
        -- local sprite9 = CCLoadSprite:createScale9Sprite("kr_liuyankuang.png")
        self.m_editBox = ccui.EditBox:create(self.ui.m_nodeHallMsg:getContentSize(), "Hospital_an.png",1)
        self.m_editBox:setFont("Helvetica",20)
        self.m_editBox:setPlaceholderFont("Helvetica",20)
        -- self.m_editBox:setPlaceHolder(kingmsgTitle)
        self.m_editBox:setFontColor(cc.c3b(209,195,147))
        self.m_editBox:setMaxLength(200)
        self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE )
        self.m_editBox:setPosition(self.ui.m_nodeHallMsg:getContentSize().width*0.5,self.ui.m_nodeHallMsg:getContentSize().height*0.5)
        local hideFun = not CCCommonUtilsForLua:isFunOpenByKey("MGPB_state_manifesto_628")
        self.m_editBox:setEnabled(hideFun)
        --Handler
        self.m_editBox:registerScriptEditBoxHandler(editBoxTextEventHandle)
        self.ui.m_nodeHallMsg:addChild(self.m_editBox,-1)
    end
    self.ui.m_lblKingdom10:setString(getLang("146381"))
    self.ui.m_lblKingdom5:setString(kingmsgTitle)
    self.ui.m_lblKingdom5:setVisible(true)
end

function KingRightsView:addParticles()
    if nil~= self.ui.m_ani1 then
        if nil ~= self.ui.m_ani2 then
            local size = self.ui.m_ani1:getContentSize()
            for i = 1, 4 do
                local fire1 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
                self.ui.m_ani1:addChild(fire1)
                fire1:setPosition(CCPoint(size.width*0.5,size.height*0.5))
                
                local fire2 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
                self.ui.m_ani2:addChild(fire2)
                fire2:setPosition(CCPoint(size.width*0.5,size.height*0.5))
            end
        end
    end
end

function KingRightsView:checkBtnIsLock(btnTabIdx)
    local lock,lockTip = false,""
    if self.fromViewKey == "fightforthrone" then
        lock = false
    else
        if btnTabIdx == 3 or btnTabIdx == 4 then
            lock = true
            lockTip = btnTabIdx == 4 and getLang("146326") or getLang("570004")
        end
    end

    return lock,lockTip
end

function KingRightsView:initTableView(tabParent)
    local tNode = tabParent:getChildByTag(100)
    local offPos = nil
    if tNode ~= nil then
        local tTable = tolua.cast(tNode,"cc.TableView")
        if tTable ~= nil then
            offPos = tTable:getContentOffset()
        end
    end
    tabParent:removeAllChildren(true)
    
    local viewSize = tabParent:getContentSize()
    local tableView = cc.TableView:create(viewSize)
    tabParent:addChild(tableView)
    tableView:setTag(100)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
    tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED) 
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    
    tableView:reloadData()
    if offPos ~= nil then
        tableView:setContentOffset(offPos)
    end
end

function KingRightsView:refreshView()
    for i=1,4 do
        self.tabNode[i]:setVisible(curTab == i)
    end
    self.ui.m_bottomNode:setVisible(curTab == 1 and curSubTab == 4)
    self.ui.m_NodeHallNormalBtns:setVisible(curTab == 1 and curSubTab == 1)
    if curTab == 1 then
        self:getShowData()

        self.ui.m_NodeBottom:setVisible(curSubTab == 1)
        self.ui.m_nodeHallNormal:setVisible(curSubTab == 1)
        self.ui.m_nodeHallDetail:setVisible(curSubTab == 4)
        if curSubTab == 1 then
            self:refreshHallNormal()
        else
            self:initTableView(self.ui.m_nodeDetailContent)
        end
    elseif curTab == 2 then
        self:getShowData()
        self:refreshInternalSkills()
        self:initTableView(self.ui.m_NodeInternalDetail)
        self.ui.m_NodeInternalDetail:setVisible(true)
        if self.kingRightData["km"] ~= nil then
            local km = CC_CMDITOA(self.kingRightData["km"])
            self.ui.m_lblInternal2:setString(km)
        end
    elseif curTab == 3 then
        self:refreshTabView3()
    elseif curTab == 4 then
        self:refreshTabView4()
    end
end

function KingRightsView:refreshHallNormal()
    self.ui.m_nodeKingPic:removeAllChildren(true)
    if not table.isNilOrEmpty(self.kingRightData) then
        local kmsg = self.kingRightData["kmsg"] or getLang("146004")
        self.ui.m_lblKingdom5:setString(kmsg)
        local km = CC_CMDITOA(self.kingRightData["km"])
        local sm = CC_CMDITOA(self.kingRightData["pm"])
        self.ui.m_lblKingdom6:setString(sm)
        self.ui.m_lblKingdom7:setString(km)
        
        local serverName = self.kingRightData["name"] or ""
        local kingName = self.kingRightData["kingName"] or ""
        local kingflag = self.kingRightData["banner"] or ""
        self.ui.m_lblKingdom1:setString(serverName)
        self.ui.m_lblKingdom2:setString(kingName)
        
        if kingflag == "" then
            kingflag = "UN.png"
        else
            if kingflag == "TW" then
                if CCCommonUtilsForLua:call("checkTaiWanFlag") then
                    kingflag = "CN"
                end
            elseif kingflag == "HK" then
                kingflag =  CCCommonUtilsForLua:call("changeHKToChinaFlag",kingflag)
            end
		    kingflag = CCCommonUtilsForLua:call("changeChinaFlag",kingflag)
            kingflag = kingflag .. ".png"
        end
        self.ui.m_nodeHallFlag:removeAllChildren(true)
        local flagSpr = CCLoadSprite:call("createSprite",kingflag)
        flagSpr:setScaleX(0.46)
        flagSpr:setScaleY(0.39)
        self.ui.m_nodeHallFlag:addChild(flagSpr)
        
        if self.kingRightData["pic"] ~= nil then 
        	local kpic = tostring(self.kingRightData["pic"])
        	local realPic = CCCommonUtilsForLua:call("getGeneralMiddleIcon", kpic)
            local sprIcon =  CCLoadSprite:call("createSprite",realPic)
            sprIcon:setScale(1.32)
            self.ui.m_nodeKingPic:addChild(sprIcon)
        end

        local timestamp = 0
        local recordMsg = ""
        local krecords = self.ctrl:getKingRightsHisData()
        if krecords ~= nil and krecords[1] ~= nil then
            timestamp = tonumber(krecords[1]["time"])/1000
            recordMsg = self.ctrl:getKingRightsHistory(1)
        end
        if self.ui.m_nodeHallRecord1:isVisible() == true then
            if timestamp > 0 then
                local timestamp1 = 0
                local recordMsg1 = ""
                if table.getn(krecords) > 1 then
                    if krecords[2] ~= nil then
                        timestamp1 = tonumber(krecords[2]["time"])/1000
                        recordMsg1 = self.ctrl:getKingRightsHistory(2)
                    end
                end
                if timestamp1 > 0 then
                    self.ui.m_recordcontentTxt2:setString(recordMsg1)
                    self.ui.m_recordTimeTxt2:setString(CCCommonUtilsForLua:call("timeStampToDate", timestamp1))

                    self.ui.m_recordcontentTxt1:setString(recordMsg)
                    self.ui.m_recordTimeTxt1:setString(CCCommonUtilsForLua:call("timeStampToDate", timestamp1))

                    self.ui.m_nodeHallRecord2:setVisible(true)
                else
                    self.ui.m_recordcontentTxt2:setString(recordMsg)
                    self.ui.m_recordTimeTxt2:setString(CCCommonUtilsForLua:call("timeStampToDate", timestamp1))
                    self.ui.m_nodeHallRecord2:setVisible(false)
                end
            else
                self.ui.m_recordcontentTxt2:setString(getLang("146342"))
                self.ui.m_nodeHallRecord2:setVisible(false)
            end
        elseif self.ui.m_nodeHallRecord:isVisible() == true then
            if timestamp > 0 then
                self.ui.m_recordcontentTxt:setString(recordMsg)
            else
                self.ui.m_recordcontentTxt:setString(getLang("146342"))
            end
        end
    else
        self.ui.m_lblKingdom6:setString("0")
        self.ui.m_lblKingdom7:setString("0")
    end
end

function KingRightsView:refreshInternalSkills()
    local function setInternalBtnLable(idx,tagId,lblText,color)
        local lblNode = self.internalButtons[idx]:getChildByTag(tagId)
        if lblNode ~= nil then
            local lblTmp = tolua.cast(lblNode,"cc.Label")
            if lblTmp ~= nil then
                lblTmp:setString(lblText)
                if color ~= nil then
                    lblTmp:setColor(color)
                end
            end
        end
    end
    local function setInternalBtnIcon(idx,tagId,icon)
        local node = self.internalButtons[idx]:getChildByTag(tagId)
        if node ~= nil then
            node:removeAllChildren(true)
            if icon ~= "" then
                local sprIcon =  CCLoadSprite:call("createSprite",icon)
                node:addChild(sprIcon)
            end
        end
    end
    local function setInternalBtnPar(idx,bPar)
        local lightSprNode = self.ui["m_skillLight"..idx]
        lightSprNode:setVisible(bPar)
        self:addKingBuildFrameAni(lightSprNode)
    end
    local kingRightsUI = self.ctrl:getKingRightsUI()
    if not kingRightsUI then
        return
    end
    local arr = kingRightsUI[2][1]
    local scnt = #arr
    for i=1,scnt do
        local skillidall = tostring(arr[i])
        local skillid,canUse = self.ctrl:getKingRightsSkillAndState(skillidall)
        
        local skillData = self.ctrl:getKingRightsSkillCfgById(skillid)
        local state = not table.isNilOrEmpty(skillData)
        self.internalButtons[i]:setVisible(state)

        if state then
            local skillName = skillData["name"]
            if skillName ~= nil then
                setInternalBtnLable(i,2,getLang(skillName),cc.c3b(221, 197, 123))
            end
            local cost = skillData["costMaterial"]
            if cost ~= nil then
                setInternalBtnLable(i,4,tostring(cost),nil)
            end
            local icon = skillData["icon"] and skillData["icon"] .. ".png" or ""
            setInternalBtnIcon(i,5,icon)

            local serverData = nil
            local havePar = false
            if self.kingRightData["kssn"] ~= nil and self.kingRightData["kssn"][skillid] ~= nil then
               serverData = self.kingRightData["kssn"][skillid]
            end
            if self.kingRightData["curSid"] == skillid and ( serverData ~= nil and atoi(serverData["et"]) > 0 ) then
                local cdtime = tonumber(serverData["et"]) / 1000
                local nT = GlobalData:call("getTimeStamp")
                local lastTime = cdtime - nT
                if lastTime > 0 then
                    havePar = true
                end
            end
            setInternalBtnPar(i,havePar)
        end
    end
end

function KingRightsView:addKingBuildFrameAni(pNode)
    if not pNode then return end
    local frameTable = {}
    for frameIdx = 0, 15 do
        local iconName = string.format("kr_Kingbuild_%d.png", frameIdx)
        local sf = CCLoadSprite:call("getSF", iconName)
        if sf == nil then break end
        frameTable[#frameTable + 1] = sf
    end

    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, 0.15)
    local frameAnimate = cc.Animate:create(frameAnimation)
    local frameRepeat = cc.RepeatForever:create(frameAnimate)
    pNode:runAction(frameRepeat)
end

function KingRightsView:refreshTabView3()
    if self.fromViewKey == "fightforthrone" then
        local node = self.ui.m_NodeKingdomRes:getChildByTag(1001)
        if not node then
            node = Drequire("game.kingrights.KingdomResNode"):create()
            node:setTag(1001)
            self.ui.m_NodeKingdomRes:addChild(node)
        end
        node:refreshNode()
    else
        self:getShowData()
        if not self.initTabView3 then
            self.initTabView3 = true
            self.ui.m_lblMillitary1:setString(getLang("146006"))
            self.ui.m_lblMillitary3:setString(getLang("146021"))
        end
        self:initTableView(self.ui.m_NodeMillitaryDetail)
        self.ui.m_NodeMillitaryDetail:setVisible(true)
        if self.kingRightData["km"] ~= nil  then
            local km = CC_CMDITOA(self.kingRightData["km"])
            self.ui.m_lblMillitary2:setString(km)
        end
    end
end

function KingRightsView:refreshTabView4()
   local node = self.ui.m_NodeManage:getChildByTag(1001)
    if not node then
        node = Drequire("game.kingrights.ManagerKingdomNode"):create({hideNodeKingdom = true})
        node:setTag(1001)
        self.ui.m_NodeManage:addChild(node)
    end
    node:refreshNode()
end

function KingRightsView:onClickBtnBack()
	self:call("closeSelf")
end

function KingRightsView:refreshDataBack()
	self.kingRightData = self.ctrl:getKingRightsData()
    self:refreshView()
end

function KingRightsView:onEnter()
    self.isClose = true
    self:setTitleName(getLang("146024"))
    self.ctrl:reqData()
    self:refreshView()

    registerScriptObserver(self, self.refreshView, "kingrights.data.update")
    registerScriptObserver(self, self.refreshDataBack, "MSG_SKILLSTATEGET_DATA")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLEVENTS_DATA")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLPERSONALUSE_BACK")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLKINGUSE_BACK")
end

function KingRightsView:onExit()
    if self.isClose == false then
        return
    end
    unregisterScriptObserver(self, "kingrights.data.update")
    unregisterScriptObserver(self, "MSG_SKILLSTATEGET_DATA")
    unregisterScriptObserver(self, "MSG_SKILLEVENTS_DATA")
    unregisterScriptObserver(self, "MSG_SKILLPERSONALUSE_BACK")
    unregisterScriptObserver(self, "MSG_SKILLKINGUSE_BACK")
    
    if nil ~= self.m_editBox then
        self.m_editBox:unregisterScriptEditBoxHandler()
    end
end

function KingRightsView:onClickTab(tabIdx)
    if curTab == tabIdx then
        return
    end
    local lock,lockTip = self:checkBtnIsLock(tabIdx)
    if lock then
        LuaController:flyHint("","",lockTip)
        return
    end
    
    curTab = tabIdx
    if curTab == 2 then
        curSubTab = 2 
    else
        curSubTab = 1
    end
    for i=1,4 do
        local bShow = false
        local bHide = true
        if i == curTab then
            bShow = true
            bHide = false
        end
        local node1 = self.ui.m_nodeBtnShow:getChildByTag(i)
        if node1 ~= nil then
            node1:setVisible(bShow)
        end
        local node2 = self.ui.m_nodeBtnHide:getChildByTag(i)
        if node2 ~= nil then
            node2:setVisible(bHide)
        end
    end
    self:setTitleName(self:getCurPageTitle(curTab))
    self:refreshView()

    local canClickArea = curTab==4 and "1" or "0"
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(canClickArea), "canClickArea")
    CCSafeNotificationCenter:call("postNotification", "KingRightsViewTab", dict)
end

function KingRightsView:getCurPageTitle(tab)
    local btnNameList = {"146024","146025","146026","146027"}
    if self.fromViewKey == "fightforthrone" then
        local selfServer = GlobalData:call("getPlayerInfo"):call("isInSelfServer")
        local manageDid = (selfServer and self.m_beKing) and "110066" or "110021" --官职=110021 / 110066=管理王国 
        btnNameList = {"146024","146025","120000",manageDid}
    end
    local name = btnNameList[tab] and getLang(btnNameList[tab]) or getLang("146024")
    return name
end

function KingRightsView:onClickDonate()
    self.isClose = false
    if curTab == 1 and curSubTab ~= 2 then
        if self.ctrl:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
            LuaController:flyHint("","",getLang("52793473"))
            return
        end
        local newLayer = Drequire('game.kingrights.KingRightsSkillView'):create(rootPath,1)
        if nil~=newLayer then
            PopupViewController:call("addPopupInView", newLayer)
        end
    end
end

function KingRightsView:onClickDestroy()
    self.isClose = false
    if curTab == 1 and curSubTab ~= 3 then
        if self.ctrl:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
            LuaController:flyHint("","",getLang("52793473"))
            return
        end
        local newLayer = Drequire('game.kingrights.KingRightsSkillView'):create(rootPath,2)
        if nil~=newLayer then
            PopupViewController:call("addPopupInView", newLayer)
        end
    end
end

function KingRightsView:onClickArrow()
    if curTab == 1 then
        if curSubTab ~= 1 then
            curSubTab = 1
            self:refreshView()
        end
    end
end

function KingRightsView:onClickInternal(tabidx)
    local kingRightsUI = self.ctrl:getKingRightsUI()
    if kingRightsUI == nil then 
        return
    end
    local skillid,canUse = self.ctrl:getKingRightsSkillAndState(tostring(kingRightsUI[2][1][tabidx]))
    local canClick = true
    if canClick == true then
        local view = Drequire('game.kingrights.KingRightsNewTipView'):create(rootPath,skillid)
        if view ~= nil then
	        PopupViewController:call("addPopupView", view)
        end
    end
end

function KingRightsView:scrollViewDidScroll(view)
end

function KingRightsView:tableCellTouched(tab,cell)
end

function KingRightsView:cellSizeForTable(tab,idx) 
    local h = 160
    if curTab == 1 then
        if curSubTab == 4 then
            local krecords = self.ctrl:getKingRightsHisData()
            if idx >= table.getn(krecords) then
                return 640, 0
            end
            local showIdx = idx + 1
            if krecords[showIdx] == nil then
                return 640, 0
            end
            local content = self.ctrl:getKingRightsHistory(showIdx)
            if content == "" then
                return 640, 0
            end
            local ttf2 = cc.Label:createWithSystemFont(content,"Helvetica",20,cc.size(515.0,0))
            ttf2:setAnchorPoint(cc.p(0,1))
            if ttf2:getContentSize().height > 50 then
                h = 100 + (ttf2:getContentSize().height - 50 )
            else
                h = 100
            end
        end
    end
    return 640, h
end

function KingRightsView:tableCellAtIndex(tab, idx)
   	if idx >= #self.showData then return end
    local luaIndex  = idx +1 
	-- local itemData =  self.showData[luaIndex]

    if curTab == 1 then
        if curSubTab == 4 then
            local krecords = self.ctrl:getKingRightsHisData()
            if idx >= table.getn(krecords) then
                return nil
            end
            local showIdx = idx + 1
            local cell = tab:dequeueCell()
            if cell ~= nil then 
                local node = cell:getChildByTag(100)
                if node ~= nil then
                    node:setData(showIdx)
                end
            else
                local node = Drequire('game.kingrights.KingRightsRecordCell'):create(rootPath,showIdx)
                if node ~= nil then
                    node:setTag(100)
                    cell = cc.TableViewCell:new()
                    cell:addChild(node)
                end
            end
            return cell
        end
    end
    if curTab == 1 then
        return nil
    end
    if curTab == 4 then
        return nil
    end
    local kingRightsUI = self.ctrl:getKingRightsUI()
    if kingRightsUI[curTab] == nil then
        return nil
    end
    local cell = tab:dequeueCell()
    if cell ~= nil then 
        local node = cell:getChildByTag(100)
        if node ~= nil then
            node:setData(curTab,curSubTab,idx + 1)
        end
    else
        local node = Drequire('game.kingrights.KingRightsCell'):create(rootPath,curTab,curSubTab,idx + 1)
        if node ~= nil then
            node:setTag(100)
            cell = cc.TableViewCell:new()
            cell:addChild(node)
        end
    end
    return cell
end

function KingRightsView:numberOfCellsInTableView(tab)
    return #self.showData
end

function KingRightsView:getShowData()
    local temp = {}
    if curTab == 1 then
        if curSubTab == 4 then
            temp = self.ctrl:getKingRightsHisData() or {}
        end
        self.showData = temp
        return
    end

    local kingRightsUI = self.ctrl:getKingRightsUI()
    if kingRightsUI == nil or kingRightsUI[curTab] == nil then
        return temp
    end
    if curTab == 3  then
        temp = kingRightsUI[curTab]
    else
        temp = kingRightsUI[curTab][curSubTab] or {}
    end
    self.showData = temp
end

function KingRightsView:onTouchBegan(x, y)
    self.touchPos = cc.p(x,y)
    return true
end

function KingRightsView:onTouchMoved(x, y)
end

function KingRightsView:touchInside(touchnode,x,y)
    if nil ~= touchnode:getParent() then
        local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = touchnode:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == true then
            return true
        end
    end
    return false
end

function KingRightsView:touchTableCell(pNode,x,y)
    local tNode = pNode:getChildByTag(100)
    if tNode ~= nil then
        local tTable = tolua.cast(tNode,"cc.TableView")
        if tTable ~= nil then
            local container = tTable:getContainer()
            if container ~= nil then
                local cList = container:getChildren()
                for k,v in pairs(cList) do
                    local tableCell = tolua.cast(v,"cc.TableViewCell")
                    if tableCell ~= nil then
                        local cellView = tableCell:getChildByTag(100)
                        if cellView ~= nil then
                            local tIn = cellView:touchInside(x,y)
                            if tIn == true then
                                local skillid = cellView:getSkillID()
                                return skillid
                            end
                        end
                    end
                end
            end
        end
    end
    return "0"
end

function KingRightsView:onTouchEnded(x, y)
    if table.isNilOrEmpty(self.kingRightData) then
        return
    end
    if cc.pGetDistance(self.touchPos,cc.p(x,y)) > 50 then
        return
    end
    for i=1,4 do
      local node1 = self.ui.m_nodeBtnShow:getChildByTag(i)
      if node1 ~= nil then
        if node1:isVisible() == true then
          if self:touchInside(node1,x,y) == true then
            self:onClickTab(i)
            return
          end
        end
      end
      local node2 = self.ui.m_nodeBtnHide:getChildByTag(i)
      if node2 ~= nil then
        if node2:isVisible() == true then
          if self:touchInside(node2,x,y) == true then
            self:onClickTab(i)
            return
          end
        end 
      end
    end
    
    if curTab == 1 then
        if curSubTab == 1 then
        	local touchinRecord = false

            if self.ui.m_nodeHallRecord1:isVisible() == true then
                if self:touchInside(self.ui.m_nodeHallRecord1,x,y) == true then
                	touchinRecord = true
                end
            elseif self.ui.m_nodeHallRecord:isVisible() == true then
                if self:touchInside(self.ui.m_nodeHallRecord,x,y) == true then
                    touchinRecord = true
                end
            end
           	if touchinRecord == true then
                self.ctrl:reqKingRightsHis()
                local krecords = self.ctrl:getKingRightsHisData()
                local hisCnt = krecords and #krecords or 0
                if hisCnt > 0 then
                    curSubTab = 4
                    self:refreshView()
                    return
                end
            end
        elseif curSubTab == 4 then
            local touchIdx = self:touchTableCell(self.ui.m_nodeDetailContent,x,y)
            touchIdx = tonumber(touchIdx) or 0
            if touchIdx > 0 then
                -- LuaController:gotoWorldTile(touchIdx)
                local dic1 = CCDictionary:create()
                dic1:setObject(CCInteger:create(tonumber(touchIdx)), "1")
                LuaController:comFunc("gotoWorldTile", dic1)
                return
            end
        end
    elseif curTab == 2 then
        for i=1,4 do
            if self:touchInside(self.internalButtons[i],x,y) == true then
                self:onClickInternal(i)
                return
            end
        end
        local skillid = self:touchTableCell(self.ui.m_NodeInternalDetail,x,y)
        if self:showTip(skillid,x,y) == true then
            return
        end
    elseif curTab == 3 then
        if self.fromViewKey == "" then
            local skillid = self:touchTableCell(self.ui.m_NodeMillitaryDetail,x,y)
            if self:showTip(skillid,x,y) == true then
                return
            end
        end
    end
end

function KingRightsView:showTip(skillid,x,y)
    if skillid == "0" then
        return false
    end
    if curTab == 2 or (curTab == 3 and self.fromViewKey == "") then
        local view = Drequire('game.kingrights.KingRightsNewTipView'):create(rootPath,skillid)
        if view ~= nil then
            PopupViewController:call("addPopupView", view)
        end
    end
    return true
end

return KingRightsView