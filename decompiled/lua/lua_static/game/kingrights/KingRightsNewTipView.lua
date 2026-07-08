KingRightsNewTipLuaView  = KingRightsNewTipLuaView or {}
ccb["KingRightsNewTipLuaView"] = KingRightsNewTipLuaView

local KingRightsNewTipView = class("KingRightsNewTipView", function() return PopupBaseView:create() end)
KingRightsNewTipView.__index = KingRightsNewTipView
function KingRightsNewTipView:create(path,sid)
    local view = KingRightsNewTipView.new()
    if view:initView(path,sid) == true then
        return view
    end
    return nil
end
function KingRightsNewTipView:initView(path,sid)
    self.rootPath = path
    self.skillid = sid
    self.waitingface = nil
    local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(true), "1")
    dic0:setObject(CCInteger:create(0), "2")
    -- if self:init(true,0) == false then
    if self:comFunc("init", dic0):getValue() == false then
        return false
    end
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.kingRightData = self.ctrl:getKingRightsData()

    -- self:setHDPanelFlag(true)
    local dic1 = CCDictionary:create()
    dic1:setObject(CCBool:create(true), "1")
    self:comFunc("setHDPanelFlag", dic1)
    -- loadLuaResource(self.rootPath  .. "/resources/kingrights.plist")
    
    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local isPad = CCCommonUtilsForLua:comFunc("isIosAndroidPad", 0):getValue()

    KingRightsNewTipLuaView.onUseClick = function()
        self:onUseClick(0)
    end
    KingRightsNewTipLuaView.onUseClick1 = function()
        self:onUseClick(1)
    end
    KingRightsNewTipLuaView.onUseClick2 = function()
        self:onUseClick(2)
    end
    local screenSize = cc.Director:getInstance():getIFWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("5.19.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = getWinSize()
    end
    
    --print("KingRightsNewTipView:initView____3")
    local  proxy = cc.CCBProxy:create()

    --print("KingRightsNewTipView:initView____4")
    local ccbiURL = "KingRightsNewTipLuaView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,KingRightsNewTipLuaView)
    if nodeccb == nil then
        return false
    end
    --print("KingRightsNewTipView:initView____5")
    if nil ~= KingRightsNewTipLuaView["m_clickArea"] then
        self.m_clickArea = tolua.cast(KingRightsNewTipLuaView["m_clickArea"],"cc.Node")
    end
    if nil == self.m_clickArea then
        return false
    end
    --print("KingRightsNewTipView:initView____6")
    if nil ~= KingRightsNewTipLuaView["m_skillName"] then
        self.m_skillName = tolua.cast(KingRightsNewTipLuaView["m_skillName"],"cc.Label")
    end
    if nil == self.m_skillName then
        return false
    end
    --print("KingRightsNewTipView:initView____7")
    if nil ~= KingRightsNewTipLuaView["m_descTxt"] then
        self.m_descTxt = tolua.cast(KingRightsNewTipLuaView["m_descTxt"],"cc.Label")
    end
    if nil == self.m_descTxt then
        return false
    end
    --print("KingRightsNewTipView:initView____8")
    if nil ~= KingRightsNewTipLuaView["m_tipsTxt"] then
        self.m_tipsTxt = tolua.cast(KingRightsNewTipLuaView["m_tipsTxt"],"cc.Label")
    end
    if nil == self.m_tipsTxt then
        return false
    end
    --print("KingRightsNewTipView:initView____9")
    if nil ~= KingRightsNewTipLuaView["m_useBtn"] then
        self.m_useBtn = tolua.cast(KingRightsNewTipLuaView["m_useBtn"],"cc.ControlButton")
    end
    if nil == self.m_useBtn then
        return false
    end
    --print("KingRightsNewTipView:initView____10")
    if nil ~= KingRightsNewTipLuaView["m_head"] then
        self.m_head = tolua.cast(KingRightsNewTipLuaView["m_head"],"cc.Node")
    end
    if nil == self.m_head then
        return false
    end
    self.m_itemNode = {}
    for i=1,5 do
        local nodeStr = "m_nodeItem" .. tostring(i)
        if nil ~= KingRightsNewTipLuaView[nodeStr] then
            self.m_itemNode[i] = tolua.cast(KingRightsNewTipLuaView[nodeStr],"cc.Node")
        end
        if nil == self.m_itemNode[i] then
            return false
        end
    end
    if nil ~= KingRightsNewTipLuaView["m_nodeBottom"] then
        self.m_nodeBottom = tolua.cast(KingRightsNewTipLuaView["m_nodeBottom"],"cc.Node")
    end
    if nil == self.m_nodeBottom then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_nodeWithBar"] then
        self.m_nodeWithBar = tolua.cast(KingRightsNewTipLuaView["m_nodeWithBar"],"cc.Node")
    end
    if nil == self.m_nodeWithBar then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_nodeBar"] then
        self.m_nodeBar = tolua.cast(KingRightsNewTipLuaView["m_nodeBar"],"cc.Node")
    end
    if nil == self.m_nodeBar then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_use1Btn"] then
        self.m_use1Btn = tolua.cast(KingRightsNewTipLuaView["m_use1Btn"],"cc.ControlButton")
    end
    if nil == self.m_use1Btn then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_use2Btn"] then
        self.m_use2Btn = tolua.cast(KingRightsNewTipLuaView["m_use2Btn"],"cc.ControlButton")
    end
    if nil == self.m_use2Btn then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_barTxt"] then
        self.m_barTxt = tolua.cast(KingRightsNewTipLuaView["m_barTxt"],"cc.Label")
    end
    if nil == self.m_barTxt then
        return false
    end
    if nil ~= KingRightsNewTipLuaView["m_sprBar"] then
        self.m_sprBar = tolua.cast(KingRightsNewTipLuaView["m_sprBar"],"ccui.Scale9Sprite")
    end
    if nil == self.m_sprBar then
        return false
    end
    --print("KingRightsNewTipView:initView____11")

    self:setContentSize(screenSize)
    -- self:addChild(nodeccb)
    self.ccbNode = nodeccb
    if isPad == true then
        self.ccbNode:setPositionY((screenSize.height-2048) * 0.5)
    else
        self.ccbNode:setPositionY((screenSize.height-852) * 0.5)
    end

    --print("KingRightsNewTipView:initView____12")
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
    -- local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    -- if touchif ~= nil then
    --     -- touchif:setTouchEnabled(true)
    --     dic1:setObject(CCBool:create(true), "1")
    --     touchif:comFunc("setTouchEnabled", dic1)
    --     touchif:registerScriptTouchHandler(onTouch)
    -- end
    local touchNode = cc.LayerColor:create()
    self:addChild(touchNode)
    touchNode:setContentSize(nodeccb:getContentSize())
    touchNode:registerScriptTouchHandler(onTouch)
    touchNode:setTouchEnabled(true)
    touchNode:addChild(nodeccb)
    --print("KingRightsNewTipView:initView____13")
    
    self.bschedule = false
    -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("102137"))
    local dic2 = CCDictionary:create()
    dic2:setObject(CCString:create(tostring("102137")), "1")
    local pStr1 = LuaController:comFunc("getLang", dic2)
    dic2:setObject(self.m_useBtn, "1")
    dic2:setObject(pStr1, "2")
    CCCommonUtilsForLua:comFunc("setButtonTitle", dic2)
    self:refreshData()


    local function onBackCMDData( ref )
        if self.waitingface == nil then
            local size = self.m_clickArea:getContentSize()
            size.height = size.height + 50
            -- self.waitingface = WaitInterface:show(self.m_clickArea, cc.p(size.width/2,(size.height/2-25)), size, 64, 0)
            local dic1 = CCDictionary:create()
            dic1:setObject(self.m_clickArea, "1")
            local pArr = CCArray:create()
            pArr:addObject(CCFloat:create(size.width / 2))
            pArr:addObject(CCFloat:create(size.height / 2 - 25))
            dic1:setObject(pArr, "2")
            local pSizeArr = CCArray:create()
            pSizeArr:addObject(CCFloat:create(size.width))
            pSizeArr:addObject(CCFloat:create(size.height))
            dic1:setObject(pSizeArr, "3")
            self.waitingface = TemporaryViewNoticController:comFunc("WaitInterface:show", dic1)
        end
    end
    local handler = self:registerHandler(onBackCMDData)
    dic2:setObject(self, "1")
    dic2:setObject(CCInteger:create(tonumber(handler)), "2")
    dic2:setObject(CCString:create(tostring("kingrights.data.sending")), "3")
    CCSafeNotificationCenter:comFunc("registerScriptObserver", dic2)
    
    local function onBackCMDData1( ref )
        --print("onBackCMDData1")
        --print(self.waitingface)
        if self.waitingface ~= nil then
            --print("self.waitingface ~= nil")
            -- self.waitingface:remove()
            -- self.waitingface:comFunc("remove", 0)
            local dic3 = CCDictionary:create()
            dic3:setObject(self.waitingface, "1")
            TemporaryViewNoticController:comFunc("WaitInterface:remove", dic3)
            self.waitingface = nil
        end
    end
    local handler1 = self:registerHandler(onBackCMDData1)
    -- CCSafeNotificationCenter:sharedNotificationCenter():registerScriptObserver(self, handler1, "kingrights.data.sended")
    dic2:setObject(self, "1")
    dic2:setObject(CCInteger:create(tonumber(handler1)), "2")
    dic2:setObject(CCString:create(tostring("kingrights.data.sended")), "3")
    CCSafeNotificationCenter:comFunc("registerScriptObserver", dic2)
    return true
end
function KingRightsNewTipView:refreshData()
    local skillCfg = self.ctrl:getKingRightsSkillCfgById(self.skillid)
    if not skillCfg then
        return 
    end
    self.localData = skillCfg
    local kssnTbl = self.kingRightData.kssn
    self.serverData = kssnTbl[self.skillid]
    if self.serverData == nil then
        local ussnTbl = self.kingRightData.ussn
        self.serverData = ussnTbl[self.skillid]
    end
    
    self:updateCondition()
    self:setTitleContent()
    self:updateContent()
end
function KingRightsNewTipView:updateCondition()
    self.condition = 0
    if self.localData ~= nil then
        if self.localData["canUse"] == false then
            self.condition = 1
            return
        end
    end
    local check,skCate,cost,have = self.ctrl:checkKingrightsPrivilige(self.localData,self.serverData,0)
    if have < cost then
        self.condition = 2
        return
    end
    if self.localData ~= nil and self.localData["effectType"] ~= nil and tonumber(self.localData["effectType"]) == 25 then
        if self.serverData ~= nil then
            if self.serverData["et"] ~= nil then
                if tonumber(self.serverData["et"]) > 0 then
                    local eT = tonumber(self.serverData["et"]) / 1000
                    local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                    if eT > nT then
                        self.condition = 6 -- 风调雨顺，持续时间
                        return
                    end
                end
            end
        end
    end
    if self.serverData ~= nil then
        if self.serverData["cd"] ~= nil then
            if tonumber(self.serverData["cd"]) > 0 then
                local eT = tonumber(self.serverData["cd"]) / 1000
                -- local nT = GlobalData:shared():getTimeStamp()
                local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                if eT > nT then
                    self.condition = 3
                    return
                end
            end
        end
    end
    if self.localData ~= nil then
        if self.localData["releaseTimes"] ~= nil then
            if tostring(self.localData["releaseTimes"]) ~= "0" then
                if tostring(self.localData["releaseTimes"]) ~= "" then
                    local nCnt = 0
                    local tCnt = tonumber(self.localData["releaseTimes"])
                    if self.serverData ~= nil then
                        if self.serverData["tut"] ~= nil then
                            nCnt = tonumber(self.serverData["tut"])
                            nCnt = math.max(0,nCnt)
                            nCnt = math.min(tCnt,nCnt)
                        end
                    end
                    local color = cc.c3b(0, 210, 157)
                    if nCnt >= tCnt then
                        self.condition = 4
                        return
                    end
                end
            end
        end
    end
    if check ~= 1 then
        self.condition = 5
        return
    end
end
function KingRightsNewTipView:playConditonAni()
    if self.condition > 1 then
        local anitag = 0
        if self.condition == 2 then
            anitag = 1
        elseif self.condition == 3 then
            anitag = 100
        elseif self.condition == 6 then
            anitag = 200
        elseif self.condition == 4 then
            anitag = 3
        elseif self.condition == 5 then
            anitag = 4
        end
        for i=1,5 do
            local tag = self.m_itemNode[i]:getTag()
            if tag == anitag then
                local tarNode = self.m_itemNode[i]
                tarNode:stopActionByTag(10000)
                local lblNode = tarNode:getChildByTag(2)
                if lblNode ~= nil then
                    local lblTmp = tolua.cast(lblNode,"cc.Label")
                    if lblTmp ~= nil then
                        local color1 = cc.c3b(234, 203, 114)
                        local color2 = cc.c3b(255, 0, 0)
                        if anitag == 4 then
                            lblTmp:setColor(color1)
                        else
                            lblTmp:setColor(color2)
                        end
                        
                        local tarCnt = 0
                        local function actionFinishCallback()
                            if math.fmod(tarCnt,2) == 0 then
                                if anitag == 4 then
                                    lblTmp:setColor(color1)
                                else
                                    lblTmp:setColor(color2)
                                end
                            else
                                if anitag == 4 then
                                    lblTmp:setColor(color2)
                                else
                                    lblTmp:setColor(color1)
                                end
                            end
                            tarCnt = tarCnt + 1
                        end
                        if anitag == 4 then
                            lblTmp:setColor(color2)
                        else
                            lblTmp:setColor(color1)
                        end

                        local seq = cc.Sequence:create(cc.DelayTime:create(0.15), cc.CallFunc:create(actionFinishCallback))
                        local action = cc.Repeat:create(seq, 5)
                        action:setTag(10000)
                        tarNode:runAction(action)
                    end
                end
            end
        end
    end
end
function KingRightsNewTipView:setTitleContent()
    if self.localData ~= nil then
        if self.localData["skillCategory"] ~= nil then
            if tonumber(self.localData["skillCategory"]) == 2 then
                -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("146336"))
                local dic1 = CCDictionary:create()
                dic1:setObject(CCString:create(tostring("146336")), "1")
                local pStr1 = LuaController:comFunc("getLang", dic1)
                dic1:setObject(self.m_useBtn, "1")
                dic1:setObject(pStr1, "2")
                CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)
            end
        end

        local sName, sTip = self.ctrl:getKingRightsSkillTip(self.skillid,true)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCString:create(tostring(sName)), "1")
        self.m_skillName:setString(LuaController:comFunc("getLang", dic1):getCString())
        -- self.m_skillName:setString(LuaController:getLang(sName))
        self.m_descTxt:setString(sTip)
        self.m_head:removeAllChildren(true)
        if self.localData["icon"] ~= nil then
            local icon = tostring(self.localData["icon"])
            if icon ~= "" then
                icon = icon .. ".png"
                -- local sprIcon = CCLoadSprite:createSprite(icon)
                local dic1 = CCDictionary:create()
                dic1:setObject(CCString:create(tostring(icon)), "1")
                local sprIcon = CCLoadSprite:comFunc("createSprite", dic1)
                self.m_head:addChild(sprIcon)
            end
        end
    end
end
function KingRightsNewTipView:updateContent()
    local dic1 = CCDictionary:create()
    local pStr1 = nil
    if self.localData ~= nil then
        if self.localData["canUse"] == false then
            -- self.m_tipsTxt:setString(LuaController:getLang("146337"))
            dic1:setObject(CCString:create(tostring("146337")), "1")
            self.m_tipsTxt:setString(LuaController:comFunc("getLang", dic1):getCString())
            self.m_useBtn:setEnabled(false)
            self.m_nodeWithBar:setVisible(false)
            return
        end
    end
    -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("102137"))
    dic1:setObject(CCString:create(tostring("102137")), "1")
    pStr1 = LuaController:comFunc("getLang", dic1)
    dic1:setObject(self.m_useBtn, "1")
    dic1:setObject(pStr1, "2")
    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1);
    self.m_tipsTxt:setString("")
    local check,skCate,cost,have = self.ctrl:checkKingrightsPrivilige(self.localData,self.serverData,0)
    --print("check_val" , check,skCate,cost,have)
    local needV,hasV,donateT,isValidate = self.ctrl:getKingrightsNeedToRelease(self.localData,self.serverData)
    local donateArrLen = #(donateT)
    if donateArrLen == 0 then
        if have >= cost then
            dic1:setObject(CCString:create(tostring("146330")), "1")
            local str1 = LuaController:comFunc("getLang", dic1):getCString()
            self:updateItemNode(1,str1,tostring(cost),cc.c3b(234, 203, 114))
            -- self:updateItemNode(1,LuaController:getLang("146330"),tostring(cost),cc.c3b(234, 203, 114))
        else
            dic1:setObject(CCString:create(tostring("146330")), "1")
            local str1 = LuaController:comFunc("getLang", dic1):getCString()
            self:updateItemNode(1,str1,tostring(cost),cc.c3b(255, 0, 0))
            -- self:updateItemNode(1,LuaController:getLang("146330"),tostring(cost),cc.c3b(255, 0, 0))
        end
    else
        dic1:setObject(CCString:create(tostring("146330")), "1")
        local str1 = LuaController:comFunc("getLang", dic1):getCString()
        self:updateItemNode(1,str1,tostring(needV),cc.c3b(234, 203, 114))
        -- self:updateItemNode(1,LuaController:getLang("146330"),tostring(needV),cc.c3b(234, 203, 114))
    end
    self.m_itemNode[1]:setTag(1)

    --print("KingRightsNewTipView:updateContent____1")
    local showIdx = 1
    dic1:setObject(CCString:create(tostring("146331")), "1")
    local tStr1 = LuaController:comFunc("getLang", dic1):getCString()
    -- if self:updateTimeRef(showIdx+1,LuaController:getLang("146331"),"cd","cd") == true then
    if self:updateTimeRef(showIdx+1,tStr1,"cd","cd") == true then
        showIdx = showIdx + 1
    end
    --print("KingRightsNewTipView:updateContent____2")
    -- if self:updateTimeRef(showIdx+1,LuaController:getLang("146332"),"et","effectTime") == true then
    dic1:setObject(CCString:create(tostring("146332")), "1")
    tStr1 = LuaController:comFunc("getLang", dic1):getCString()
    if self.localData ~= nil and self.localData["effectType"] ~= nil and tonumber(self.localData["effectType"]) == 25 then
    else
        if self:updateTimeRef(showIdx+1,tStr1,"et","effectTime") == true then
            showIdx = showIdx + 1
        end
    end
    --print("KingRightsNewTipView:updateContent____3")

    if self.localData ~= nil then
        if self.localData["releaseTimes"] ~= nil then
            if tostring(self.localData["releaseTimes"]) ~= "0" then
                if tostring(self.localData["releaseTimes"]) ~= "" then
                    local nCnt = 0
                    local tCnt = tonumber(self.localData["releaseTimes"])
                    if self.serverData ~= nil then
                        if self.serverData["tut"] ~= nil then
                            nCnt = tonumber(self.serverData["tut"])
                            nCnt = math.max(0,nCnt)
                            nCnt = math.min(tCnt,nCnt)
                        end
                    end
                    local color = cc.c3b(234, 203, 114)   --cc.c3b(0, 210, 157)
                    if nCnt >= tCnt then
                        color = cc.c3b(255, 0, 0)
                    end
                    -- self:updateItemNode(showIdx+1,"KingdomMaterial.png",tostring(nCnt) .. "/"..tostring(tCnt),cc.c3b(0, 210, 157))
                    -- self:updateItemNode(showIdx+1,LuaController:getLang("146333"),tostring(tCnt-nCnt) .. "/"..tostring(tCnt),color)
                    dic1:setObject(CCString:create(tostring("146333")), "1")
                    tStr1 = LuaController:comFunc("getLang", dic1):getCString()
                    self:updateItemNode(showIdx+1,tStr1,tostring(tCnt-nCnt) .. "/"..tostring(tCnt),color)
                    showIdx = showIdx + 1
                    self.m_itemNode[showIdx]:setTag(3)
                end
            end
        end
        local needAddStr = ""
        if self.localData["privilige"] ~= nil then
            local privilige = tostring(self.localData["privilige"])
            if privilige == "0" then
                -- self:updateItemNode(showIdx5,"","",cc.c3b(234, 203, 114))
            elseif privilige == "" then
                -- self:updateItemNode(showIdx,"","",cc.c3b(234, 203, 114))
            else
                local addStr = ""
                if string.find(privilige,";") ~= nil then
                    local rightArr = string.split(privilige,";")
                    for i,v in ipairs(rightArr) do
                        -- local offName = CCCommonUtilsForLua:getPropById(tostring(v),"name")
                        dic1:setObject(CCString:create(tostring(v)), "1")
                        dic1:setObject(CCString:create(tostring("name")), "2")
                        local offName = CCCommonUtilsForLua:comFunc("getPropById", dic1):getCString()
                        if addStr == "" then
                            -- addStr = LuaController:getLang(offName)
                            dic1:setObject(CCString:create(tostring(offName)), "1")
                            addStr = LuaController:comFunc("getLang", dic1):getCString()
                        else
                            -- addStr = addStr .. " , " .. LuaController:getLang(offName)
                            dic1:setObject(CCString:create(tostring(offName)), "1")
                            addStr = addStr .. " , " .. LuaController:comFunc("getLang", dic1):getCString()
                        end
                    end
                else
                    -- local offName1 = CCCommonUtilsForLua:getPropById(tostring(privilige),"name")
                    dic1:setObject(CCString:create(tostring(privilige)), "1")
                    dic1:setObject(CCString:create(tostring("name")), "2")
                    local poffName1 = CCCommonUtilsForLua:comFunc("getPropById", dic1)
                    -- addStr = LuaController:getLang(offName1)
                    dic1:setObject(poffName1, "1")
                    addStr = LuaController:comFunc("getLang", dic1):getCString()
                end
                needAddStr = addStr
                if addStr ~= "" then
                    showIdx = showIdx + 1
                    -- if check == 1 then
                        -- self:updateItemNode(showIdx,LuaController:getLang("146329"),addStr,cc.c3b(234, 203, 114))
                        dic1:setObject(CCString:create(tostring("146329")), "1")
                        local str1 = LuaController:comFunc("getLang", dic1):getCString()
                        self:updateItemNode(showIdx,str1,addStr,cc.c3b(234, 203, 114))
                    -- else
                        -- self:updateItemNode(showIdx,LuaController:getLang("146329"),addStr,cc.c3b(255, 0, 0))
                    -- end
                    self.m_itemNode[showIdx]:setTag(4)
                end
            end
        end
        if donateArrLen > 0 then
            if isValidate == false then
                self.m_tipsTxt:setVisible(false)
                self.m_useBtn:setVisible(false)
                local maxL = self.m_nodeBar:getContentSize().width
                local barL = math.min(hasV / needV * maxL,maxL) 
                if barL > 5 then
                    self.m_sprBar:setContentSize(cc.size(barL,self.m_nodeBar:getContentSize().height))
                    if self.m_sprBar:isVisible() == false then
                        self.m_sprBar:setVisible(true)
                    end
                else
                    self.m_sprBar:setVisible(false)
                end
                self.m_barTxt:setString(hasV .. "/" .. needV)
                if donateArrLen > 1 then
                    -- CCCommonUtilsForLua:setButtonTitle(self.m_use1Btn,LuaController:getLang1("146369",tostring(donateT[1])))
                    dic1:setObject(CCString:create(tostring("146369")), "1")
                    dic1:setObject(CCString:create(tostring(donateT[1])), "2")
                    pStr1 = LuaController:comFunc("getLang1", dic1)
                    dic1:setObject(self.m_use1Btn, "1")
                    dic1:setObject(pStr1, "2")
                    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)

                    -- CCCommonUtilsForLua:setButtonTitle(self.m_use2Btn,LuaController:getLang1("146369",tostring(donateT[2])))
                    dic1:setObject(CCString:create(tostring("146369")), "1")
                    dic1:setObject(CCString:create(tostring(donateT[2])), "2")
                    pStr1 = LuaController:comFunc("getLang1", dic1)
                    dic1:setObject(self.m_use2Btn, "1")
                    dic1:setObject(pStr1, "2")
                    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)

                    self.m_use1Btn:setPositionY(self.m_use2Btn:getPositionY() + 100)
                    self.m_use2Btn:setVisible(true)
                    self.m_use1Btn:setEnabled(true)
                    self.m_use2Btn:setEnabled(true)
                    self.m_nodeWithBar:setVisible(true)
                elseif donateArrLen > 0 then
                    -- CCCommonUtilsForLua:setButtonTitle(self.m_use1Btn,LuaController:getLang1("146369",tostring(donateT[1])))
                    dic1:setObject(CCString:create(tostring("146369")), "1")
                    dic1:setObject(CCString:create(tostring(donateT[1])), "2")
                    pStr1 = LuaController:comFunc("getLang1", dic1)
                    dic1:setObject(self.m_use1Btn, "1")
                    dic1:setObject(pStr1, "2")
                    CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)

                    self.m_use2Btn:setVisible(false)
                    self.m_use1Btn:setPositionY(self.m_use2Btn:getPositionY() + 50)
                    self.m_use1Btn:setEnabled(true)
                    self.m_nodeWithBar:setVisible(true)
                end
            else
                -- self.m_tipsTxt:setString(LuaController:getLang("146349"))
                dic1:setObject(CCString:create(tostring("146349")), "1")
                self.m_tipsTxt:setString(LuaController:comFunc("getLang", dic1):getCString())

                self.m_tipsTxt:setVisible(true)
                self.m_useBtn:setVisible(false)
                self.m_nodeWithBar:setVisible(false)
            end
        else
            if self.localData["effectType"] ~= nil then
                if tonumber(self.localData["effectType"]) == 16 then
                    if self.condition == 3 then
                        local valueStr = cc.UserDefault:getInstance():getStringForKey("__kingrights__searchValue")
                        if string.len(valueStr) > 0 then
                            local valueArr = string.split(valueStr,"|")
                            if (valueArr[#valueArr])  == string.format("%d",self.serverData["cd"]/1000) then
                                -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("146365"))
                                dic1:setObject(CCString:create(tostring("146365")), "1")
                                pStr1 = LuaController:comFunc("getLang", dic1)
                                dic1:setObject(self.m_use1Btn, "1")
                                dic1:setObject(pStr1, "2")
                                CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)
                            end
                        end     
                    end
                end
            end
            self.m_useBtn:setEnabled(true)
            self.m_nodeWithBar:setVisible(false)
            self.m_useBtn:setVisible(true)
            self.m_tipsTxt:setVisible(true)
        end
        if self.localData["effectType"] ~= nil and tonumber(self.localData["effectType"]) == 25 then --风调雨顺
            self.m_tipsTxt:setVisible(true)
            self.m_tipsTxt:setString(getLang("146399"))
            self.m_tipsTxt:setSystemFontSize(16)
            --释放条件146397   持续时间146332   需要官职：146329
            self:updateItemNode(1,getLang("146397"),getLang("146398"),cc.c3b(234, 203, 114))
            self:updateTimeRef(2,getLang("146332"),"et","effectTime")
            if needAddStr ~= "" then
                self:updateItemNode(3,getLang("146329"),needAddStr,cc.c3b(234, 203, 114))        
            end
            self:updateItemNode(4,"","",cc.c3b(234, 203, 114))   
        else
            self.m_tipsTxt:setSystemFontSize(20)
        end

    end

    --print("KingRightsNewTipView:updateContent____4")
    local hideCnt= 5-showIdx
    if showIdx < 5 then
        for i=showIdx+1,5 do
            -- self.m_itemNode[i]:setVisible(false)
            self:updateItemNode(i," "," ",cc.c3b(0, 210, 157))
            self.m_itemNode[i]:setTag(-1)
        end
    end
    --print("KingRightsNewTipView:updateContent____5")
    -- self.m_nodeBottom:setPositionY(80*hideCnt)
    -- self.m_clickArea:setContentSize(cc.size(640,760.0-80*hideCnt))
    -- self.m_nodeBottom:setPositionY(160+40*hideCnt)
    -- self.m_clickArea:setContentSize(cc.size(640,600.0-40*hideCnt))
end
function KingRightsNewTipView:updateTimeLabel(node,prop)
    local dic1 = CCDictionary:create()
    local lblNode = node:getChildByTag(2)
    if lblNode ~= nil then
        local lblTmp = tolua.cast(lblNode,"cc.Label")
        if lblTmp ~= nil then
            if self.serverData ~= nil then
                if self.serverData[prop] ~= nil then
                    local eT = tonumber(self.serverData[prop]) / 1000
                    -- local nT = GlobalData:shared():getTimeStamp()
                    local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                    if eT > nT then
                        -- lblTmp:setString(LuaController:getSECLang((eT - nT)))
                        dic1:setObject(CCInteger:create(tonumber(eT - nT)), "1")
                        lblTmp:setString(LuaController:comFunc("getSECLang", dic1):getCString())
                        return true
                    end
                end
            end
        end
    end
    return false
end
function KingRightsNewTipView:scheduleBack()
    -- print("KingRightsNewTipView:scheduleBack___in")
    local dic1 = CCDictionary:create()
    local tickCD , tickET = false,false
    for i=1,4 do
        local node = self.m_itemNode[i]
        local iTag = node:getTag()
        -- print (i)
        -- print(iTag)
        if iTag == 100 then
            tickCD = self:updateTimeLabel(node,"cd")
            if tickCD == false then
                -- self:updateTimeRef(i,LuaController:getLang("146331"),"cd","cd")
                dic1:setObject(CCString:create(tostring("146331")), "1")
                local str = LuaController:comFunc("getLang", dic1):getCString()
                self:updateTimeRef(i, str, "cd", "cd")
            end
        elseif iTag == 200 then
            tickET = self:updateTimeLabel(node,"et")
            if tickET == false then
                -- self:updateTimeRef(i,LuaController:getLang("146332"),"et","effectTime")
                dic1:setObject(CCString:create(tostring("146332")), "1")
                local str = LuaController:comFunc("getLang", dic1):getCString()
                self:updateTimeRef(i, str, "et", "effectTime")
            end
        end
    end
    if tickCD == false then
        self:updateCondition()
        if tickET == false then
        	self.bschedule = false
            self.m_nodeBottom:stopAllActions()
        end
    end
end
function KingRightsNewTipView:updateTimeRef(idx,icon,propS,propL)
    -- body
    -- print "KingRightsNewTipView:updateTimeRef"
    local color = cc.c3b(234, 203, 114)
    if self.serverData ~= nil then
        if self.serverData[propS] ~= nil then
            if tonumber(self.serverData[propS]) > 0 then
                local eT = tonumber(self.serverData[propS]) / 1000
                -- local nT = GlobalData:shared():getTimeStamp()
                local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                if eT > nT then
                    if propS == "cd" then
                        color = cc.c3b(255, 0, 0)
                        self.m_itemNode[idx]:setTag(100)
                    elseif propS == "et" then
                        color = cc.c3b(0, 210, 157)
                        self.m_itemNode[idx]:setTag(200)
                    end
                    -- self:updateItemNode(idx,icon,LuaController:getSECLang((eT - nT)),color)
                    local dic1 = CCDictionary:create()
                    dic1:setObject(CCInteger:create(tonumber(eT - nT)), "1")
                    local str1 = LuaController:comFunc("getSECLang", dic1):getCString()
                    self:updateItemNode(idx,icon,str1,color)
                    if self.bschedule == false then
                        self.bschedule = true
                        schedule(self.m_nodeBottom,scheduleDealWithFunc({target = self}),1) 
                    end
                    return true
                end
            end
        end
    end
    self.m_itemNode[idx]:setTag(-1)
    if self.localData ~= nil then
        if self.localData[propL] ~= nil then
            if tostring(self.localData[propL]) ~= "0" then
                if tostring(self.localData[propL]) ~= "" then
                    -- self:updateItemNode(idx,icon,LuaController:getSECLang(tonumber(self.localData[propL]) * 60 ),color)
                    local dic1 = CCDictionary:create()
                    dic1:setObject(CCInteger:create(tonumber(self.localData[propL]) * 60), "1")
                    local str1 = LuaController:comFunc("getSECLang", dic1):getCString()
                    self:updateItemNode(idx,icon,str1,color)
                    return true
                end
            end
        end
    end
    return false
end
function KingRightsNewTipView:updateItemNode(idx,icon,tip,color)
    if idx < 1 then
        return
    end
    if idx > 5 then
        return
    end
    local node = self.m_itemNode[idx]
    -- local picNode = node:getChildByTag(1)
    -- if picNode ~= nil then
    --     picNode:removeAllChildren(true)
    --     local sprIcon = CCLoadSprite:createSprite(icon)
    --     picNode:addChild(sprIcon)
    -- end
    local lblNode1 = node:getChildByTag(1)
    if lblNode1 ~= nil then
        local lblTmp1 = tolua.cast(lblNode1,"cc.Label")
        if lblTmp1 ~= nil then
            lblTmp1:setString(icon)
        end
    end

    local lblNode = node:getChildByTag(2)
    if lblNode ~= nil then
        local lblTmp = tolua.cast(lblNode,"cc.Label")
        if lblTmp ~= nil then
            lblTmp:setString(tip)
            if color ~= nil then
                lblTmp:setColor(color)
            end
            local tmpH = lblTmp:getContentSize().height
            --print("lblheight is " , tmpH)
            if tmpH > 30 then
                lblTmp:setPositionY(26-tmpH*0.5)
            else
                lblTmp:setPositionY(13.0)
            end
        end
    end
end
function KingRightsNewTipView:onTouchBegan(x, y)
    return true
end
function KingRightsNewTipView:onTouchMoved(x, y)
end
function KingRightsNewTipView:onTouchEnded(x, y)
    if nil ~= self.m_clickArea:getParent() then
        local pos = self.m_clickArea:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_clickArea:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false then
            --print("KingRightsNewTipView:touchInside__3")
            -- self:closeSelf()
            self:comFunc("closeSelf", 0)
            return
        end
    end
    --print("KingRightsNewTipView:onTouchEnded")
end
function KingRightsNewTipView:onUseClick(dIdx)
    if self.ctrl:getKingRightsInCurrentServerId() ~= nil and isFunOpenByKey("fight_throne_ui") then
        LuaController:flyHint("","",getLang("52793473"))
        return
    end
    
    local dic1 = CCDictionary:create()
    local pStr1 = nil
    if self.ctrl:getKingRightsCanOpIncrossServer() == false then
      -- LuaController:flyHint("","",LuaController:getLang("146393"))
      dic1:setObject(CCString:create(tostring("146393")), "1")
      pStr1 = LuaController:comFunc("getLang", dic1)
      dic1:setObject(CCString:create(tostring("")), "1")
      dic1:setObject(CCString:create(tostring("")), "2")
      dic1:setObject(pStr1, "3")
      LuaController:comFunc("flyHint", dic1)
      return
    end
    if self.localData ~= nil then
        if self.localData["effectType"] ~= nil then
            if tonumber(self.localData["effectType"]) == 16 then
                if self.condition == 3 then
                    local valueStr = cc.UserDefault:getInstance():getStringForKey("__kingrights__searchValue")
                    if string.len(valueStr) > 0 then
                        local valueArr = string.split(valueStr,"|")
                        if (valueArr[#valueArr])  ==  string.format("%d",self.serverData["cd"]/1000) then
                            self:sureToUse(0)
                            return
                        end
                    end     
                end
            end
        end
    end

    if self.condition > 0 then
        self:playConditonAni()
        return
    end
    
    if self.serverData ~= nil then
        if self.serverData["et"] ~= nil then
            local eT = tonumber(self.serverData["et"]) / 1000
            -- local nT = GlobalData:shared():getTimeStamp()
            local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
            if eT > nT then
                local function confirmFun()
                    self:sureToUse(dIdx)
                end
                -- local tip = LuaController:getLang("146334")
                dic1:setObject(CCString:create(tostring("146334")), "1")
                local tip = LuaController:comFunc("getLang", dic1):getCString()

                -- if self.localData ~= nil then
                --     if self.localData["skillCategory"] ~= nil then
                --         if tonumber(self.localData["skillCategory"]) == 2 then
                --             tip = LuaController:getLang("146335")
                --         end
                --     end
                -- end
                local fun = cc.CallFunc:create(confirmFun)
                -- local dialog = YesNoDialog:show(tip,fun)
                -- dialog:showCancelButton()
                dic1 = CCDictionary:create()
                dic1:setObject(CCString:create(tostring(tip)),"1")
                dic1:setObject(fun,"2")
                local dialog = TemporaryViewNoticController:comFunc("YesNoDialog:show",dic1)
                dic1:setObject(dialog, "1")
                TemporaryViewNoticController:comFunc("YesNoDialog:showCancelButton", dic1)
                return
            end
        end
    end

    if self:checkSkillCategoryIS2() == true then
        return 
    end

    self:sureToUse(dIdx)
end
function KingRightsNewTipView:checkSkillCategoryIS2()
    if self.localData == nil then
        return false
    end
    if self.localData["skillCategory"] == nil then
        return false
    end
    local kssnTbl = self.kingRightData.kssn
    if kssnTbl == nil then
        return false
    end
    if tonumber(self.localData["skillCategory"]) == 2 then
        for k,v in pairs(kssnTbl) do
            local skillCfg = self.ctrl:getKingRightsSkillCfgById(k)
            if skillCfg and atoi(skillCfg["skillCategory"]) == 2 and v["et"] ~= nil then
                local eT1 = tonumber(v["et"]) / 1000
                local nT1 = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                if eT1 > nT1 then
                    local function confirmFun()
                        self:sureToUse(0)
                    end
                    local fun = cc.CallFunc:create(confirmFun)
                    local pStr1 = getLang(self.localData["name"])
                    local pStr2 = getLang(skillCfg["name"])
                    local preplaceStr = getLang("146335",pStr1,pStr2)

                    local dic2 = CCDictionary:create()
                    dic2:setObject(preplaceStr, "1")
                    dic2:setObject(fun, "2")
                    local dialog = TemporaryViewNoticController:comFunc("YesNoDialog:show", dic2)
                    dic2:setObject(dialog, "1")
                    TemporaryViewNoticController:comFunc("YesNoDialog:showCancelButton", dic2)

                    return true
                end
            end
        end
    end

    return false
end
function KingRightsNewTipView:sureToUse(dIdx)
    local dic1 = CCDictionary:create()
    local effectT = 0
    if self.localData ~= nil then
        if self.localData["effectType"] ~= nil then
            effectT = tonumber(self.localData["effectType"])
        end
    end
    --print("KingRightsNewTipView__effT",effectT)
    -- 强制拆除，禁军令，给目标开罩，定位
    if effectT == 12 or effectT == 14 or effectT == 15 or effectT == 16 then
        --print("KingRightsNewTipView__effT 1")
        local newLayer = Drequire('game.kingrights.KingRightsFindCityView'):create(self.rootPath,self.localData,self.serverData)
        if nil ~= newLayer then
            --print("KingRightsNewTipView__effT 2")
            -- PopupViewController:getInstance():addPopupView(newLayer)
            dic1:setObject(newLayer, "1")
            PopupViewController:comFunc("addPopupView", dic1)
        end
        --print("KingRightsNewTipView__effT 3")
        -- self:closeSelf()
        self:comFunc("closeSelf", 0)
    -- 丰收
    elseif effectT == 17 then

        -- if CCCommonUtilsForLua:checkVersion("2.0.14") == false then
        dic1:setObject(CCString:create(tostring("2.0.14")), "1")
        if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == false then
            return
        end

        -- local newLayer = MoveToView:create(1)
        dic1:setObject(CCInteger:create(1), "1")
        local newLayer = TemporaryViewNoticController:comFunc("MoveToView:create", dic1)
        if nil ~= newLayer then
            --print("KingRightsNewTipView__effT 2")
            -- PopupViewController:getInstance():addPopupView(newLayer)
            dic1:setObject(newLayer, "1")
            PopupViewController:comFunc("addPopupView", dic1)
        end
        --print("KingRightsNewTipView__effT 3")
        -- self:closeSelf()
        self:comFunc("closeSelf", 0)
    -- 红包
    elseif  effectT == 19  then
        -- local officer =  GlobalData:shared():getPlayerInfo():getProperty("officer")
        local officer = GlobalData:comFunc("getPlayerInfo", 0):getProperty("officer")

        -- local pName = GlobalData:shared():getPlayerInfo():getProperty("name")
        local pName = GlobalData:comFunc("getPlayerInfo", 0):getProperty("name")

        if officer ~= "" then
            if pName ~= "" then
                -- local offName1 = CCCommonUtilsForLua:getPropById(officer,"name")
                dic1:setObject(CCString:create(tostring(officer)), "1")
                dic1:setObject(CCString:create(tostring("name")), "2")
                local poffName1 = CCCommonUtilsForLua:comFunc("getPropById", dic1)
                dic1:setObject(poffName1, "1")
                local pStr1 = LuaController:comFunc("getLang", dic1)
                dic1:setObject(CCString:create(tostring("146367")), "1")
                dic1:setObject(pStr1, "2")
                dic1:setObject(CCString:create(tostring(pName)), "3")
                local pValue = LuaController:comFunc("getLang2", dic1):getCString()
                -- local pValue = LuaController:getLang2("146367",LuaController:getLang(offName1),pName)
                if self.ctrl:reqSendUseSkill(self.skillid,dIdx,pValue) == true then
                    self.m_useBtn:setEnabled(false)
                    self.m_use1Btn:setEnabled(false)
                    self.m_use2Btn:setEnabled(false)
                end
            end
        end
    else
        if self.ctrl:reqSendUseSkill(self.skillid,dIdx,"") == true then
            self.m_useBtn:setEnabled(false)
            self.m_use1Btn:setEnabled(false)
            self.m_use2Btn:setEnabled(false)
        end
    end
end

function KingRightsNewTipView:refreshView()
    self:refreshData()
    CCSafeNotificationCenter:call("postNotification", "kingrights.data.update")
end

function KingRightsNewTipView:onEnter()
    registerScriptObserver(self, self.refreshView, "MSG_SKILLPERSONALUSE_BACK")
    registerScriptObserver(self, self.refreshView, "MSG_SKILLKINGUSE_BACK")
end

function KingRightsNewTipView:onExit()
    local chechV = "2.0.13"
    local dic1 = CCDictionary:create()
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(self.rootPath .. "/resources/" , "kingrights")
        else
            releaseLuaResource(self.rootPath .. "/resources/kingrights")
        end
    end
    unregisterScriptObserver(self, "kingrights.data.sending")
    unregisterScriptObserver(self, "kingrights.data.sended")
    unregisterScriptObserver(self, "MSG_SKILLPERSONALUSE_BACK")
    unregisterScriptObserver(self, "MSG_SKILLKINGUSE_BACK")
    if self.waitingface ~= nil then
        -- self.waitingface:remove()
        dic1:setObject(self.waitingface, "1")
        TemporaryViewNoticController:comFunc("WaitInterface:remove", dic1)
        self.waitingface = nil
    end
    self.m_nodeBottom:stopAllActions()
    -- local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    -- if touchif ~= nil then
    --     -- touchif:setTouchEnabled(true)
    --     dic1:setObject(CCBool:create(true), "1")
    --     touchif:comFunc("setTouchEnabled", dic1)
    --     touchif:unregisterScriptTouchHandler()
    -- end
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end

return KingRightsNewTipView