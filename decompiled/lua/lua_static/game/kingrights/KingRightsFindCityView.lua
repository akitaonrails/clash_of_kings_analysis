KingRightsFindCityLuaView  = KingRightsFindCityLuaView or {}
ccb["KingRightsFindCityLuaView"] = KingRightsFindCityLuaView

--print "KingRightsFindCityView__0"
local KingRightsFindCityView = class("KingRightsFindCityView", function() return PopupBaseView:create() end )
KingRightsFindCityView.__index = KingRightsFindCityView

function KingRightsFindCityView:create(path,lData,sData)
    local view = KingRightsFindCityView.new()
    if view:initView(path,lData,sData) == true then
        return view
    end
    return nil
end
--print "KingRightsFindCityView__2"
function KingRightsFindCityView:initView(path,lData,sData)
    --print("KingRightsFindCityView:initView____1")
    self.rootPath = path
    self.localData = lData
    self.serverData = sData
    self.citylv = 0
    self.cityname = ""
    self.cityindex = nil
    self.waitingface = nil
    self.cityPicVer = 0
    self.cityPic = "" 
    self.cityUID = ""
    self.cmdType = ""
    self.cmdValue = ""

    -- if self:init(true,0) == false then
    local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(true), "1")
    dic0:setObject(CCInteger:create(0), "2")
    if self:comFunc("init", dic0):getValue() == false then
        return false
    end

    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.kingRightsUI = self.ctrl:getKingRightsUI()

    --print("KingRightsFindCityView:initView____2")
    -- self:setHDPanelFlag(true)
    local dic1 = CCDictionary:create()
    dic1:setObject(CCBool:create(true), "1")
    self:comFunc("setHDPanelFlag", dic1)

    loadLuaResource(self.rootPath  .. "/resources/kingrights.plist")
    -- CCLoadSprite:doResourceByWorldIndex(4,true)
    local headFile = cc.FileUtils:getInstance():getWritablePath() .. "dresource/HeadIcon.plist"
    loadLuaResource(headFile)

    KingRightsFindCityLuaView.onUseClick = function()
        self:onUseClick()
    end

    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad()
    local isPad = CCCommonUtilsForLua:comFunc("isIosAndroidPad", 0):getValue()
    --print("KingRightsFindCityView:initView____3")
    local  proxy = cc.CCBProxy:create()

    --print("KingRightsFindCityView:initView____4")
    local ccbiURL = "KingRightsFindCityLuaView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy,KingRightsFindCityLuaView)
    if nodeccb == nil then
        return false
    end
    --print("KingRightsFindCityView:initView____5")
    if nil ~= KingRightsFindCityLuaView["m_touchNode"] then
        self.m_touchNode = tolua.cast(KingRightsFindCityLuaView["m_touchNode"],"cc.Node")
    end
    if nil == self.m_touchNode then
        return false
    end
    --print("KingRightsFindCityView:initView____6")
    if nil ~= KingRightsFindCityLuaView["m_lblTitle"] then
        self.m_lblTitle = tolua.cast(KingRightsFindCityLuaView["m_lblTitle"],"cc.Label")
    end
    if nil == self.m_lblTitle then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_lblTitle1"] then
        self.m_lblTitle1 = tolua.cast(KingRightsFindCityLuaView["m_lblTitle1"],"cc.Label")
    end
    if nil == self.m_lblTitle1 then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_searchNode"] then
        self.m_searchNode = tolua.cast(KingRightsFindCityLuaView["m_searchNode"],"cc.Node")
    end
    if nil == self.m_searchNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_hintText"] then
        self.m_hintText = tolua.cast(KingRightsFindCityLuaView["m_hintText"],"cc.Label")
    end
    if nil == self.m_hintText then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_nodeCity"] then
        self.m_nodeCity = tolua.cast(KingRightsFindCityLuaView["m_nodeCity"],"cc.Node")
    end
    if nil == self.m_nodeCity then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_nodeCityPic"] then
        self.m_nodeCityPic = tolua.cast(KingRightsFindCityLuaView["m_nodeCityPic"],"cc.Node")
    end
    if nil == self.m_nodeCityPic then
        return false
    end
    --print("KingRightsFindCityView:initView____7")
    if nil ~= KingRightsFindCityLuaView["m_lblCityName"] then
        self.m_lblCityName = tolua.cast(KingRightsFindCityLuaView["m_lblCityName"],"cc.Label")
    end
    if nil == self.m_lblCityName then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_pointTouchNode"] then
        self.m_pointTouchNode = tolua.cast(KingRightsFindCityLuaView["m_pointTouchNode"],"cc.Node")
    end
    if nil == self.m_pointTouchNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_lblCityLv"] then
        self.m_lblCityLv = tolua.cast(KingRightsFindCityLuaView["m_lblCityLv"],"cc.Label")
    end
    if nil == self.m_lblCityLv then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_cLayerLine"] then
        self.m_cLayerLine = tolua.cast(KingRightsFindCityLuaView["m_cLayerLine"],"cc.LayerColor")
    end
    if nil == self.m_cLayerLine then
        return false
    end
    --print("KingRightsFindCityView:initView____8")
    if nil ~= KingRightsFindCityLuaView["m_spointNode"] then
        self.m_spointNode = tolua.cast(KingRightsFindCityLuaView["m_spointNode"],"cc.Node")
    end
    if nil == self.m_spointNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_xLabel"] then
        self.m_xLabel = tolua.cast(KingRightsFindCityLuaView["m_xLabel"],"cc.Label")
    end
    if nil == self.m_xLabel then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_xNode"] then
        self.m_xNode = tolua.cast(KingRightsFindCityLuaView["m_xNode"],"cc.Node")
    end
    if nil == self.m_xNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_yLabel"] then
        self.m_yLabel = tolua.cast(KingRightsFindCityLuaView["m_yLabel"],"cc.Label")
    end
    if nil == self.m_yLabel then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_yNode"] then
        self.m_yNode = tolua.cast(KingRightsFindCityLuaView["m_yNode"],"cc.Node")
    end
    if nil == self.m_yNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_useBtn"] then
        self.m_useBtn = tolua.cast(KingRightsFindCityLuaView["m_useBtn"],"cc.ControlButton")
    end
    if nil == self.m_useBtn then
        return false
    end
    --print("KingRightsFindCityView:initView____9")
    if nil ~= KingRightsFindCityLuaView["m_snameNode"] then
        self.m_snameNode = tolua.cast(KingRightsFindCityLuaView["m_snameNode"],"cc.Node")
    end
    if nil == self.m_snameNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_nNode"] then
        self.m_nNode = tolua.cast(KingRightsFindCityLuaView["m_nNode"],"cc.Node")
    end
    if nil == self.m_nNode then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_lblNameCD"] then
        self.m_lblNameCD = tolua.cast(KingRightsFindCityLuaView["m_lblNameCD"],"cc.Label")
    end
    if nil == self.m_lblNameCD then
        return false
    end
    if nil ~= KingRightsFindCityLuaView["m_sprNameCD"] then
        self.m_sprNameCD = tolua.cast(KingRightsFindCityLuaView["m_sprNameCD"],"ccui.Scale9Sprite")
    end
    if nil == self.m_sprNameCD then
        return false
    end

    -- self.m_headImgNode = HFHeadImgNode:create()
    self.m_headImgNode = HFHeadImgNode:call("create")
    local imgRef = tolua.cast(self.m_headImgNode,"cc.Ref")
    if imgRef ~= nil then
       imgRef:retain()
       --print("KingRightsFindCityView:initView____11")
    end
    self.m_editBoxX = nil
    self.m_editBoxY = nil
    self.m_editBoxName = nil

    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    local screenSize = cc.Director:getInstance():getIFWinSize()
    local versionDict = CCDictionary:create()
    versionDict:setObject(CCString:create(tostring("5.19.0")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", versionDict):getValue() then
        screenSize = getWinSize()
    end
    self:setContentSize(screenSize)
    nodeccb:setPositionY((screenSize.height - nodeccb:getContentSize().height)*0.5)

    --print("KingRightsFindCityView:initView____12")
    local function onNodeEvent(event)
        if event == "enter" then
            
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        --MyPrint("onTouch .. ", eventType, "x : ", x, " y : ", y)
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

    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    self.touchLayer:registerScriptTouchHandler(onTouch)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

    --print("KingRightsFindCityView:initView____13")

    --print("KingRightsFindCityView:initView____14")
    self:refreshView()

    --print("KingRightsFindCityView:initView____15")
    return true
end
--print "KingRightsFindCityView__3"
function KingRightsFindCityView:onUseClick()
    -- body
    if self.m_snameNode:isVisible() == true then
        self:gotoPoint()
    elseif self.m_spointNode:isVisible() == true then
        if self.localData ~= nil then
            if self.localData["effectType"] ~= nil then
                local showTip = ""
                local skillType = tonumber(self.localData["effectType"])
                local dic1 = CCDictionary:create()
                if skillType == 12 then -- 强制拆除
                    -- showTip = LuaController:getLang1("146350",self.cityname)
                    dic1:setObject(CCString:create(tostring("146350")), "1")
                elseif skillType == 14 then -- 禁军令
                    -- showTip = LuaController:getLang1("146353",self.cityname)
                    dic1:setObject(CCString:create(tostring("146353")), "1")
                elseif skillType == 15 then -- 给目标开罩
                    -- showTip = LuaController:getLang1("146355",self.cityname)
                    dic1:setObject(CCString:create(tostring("146355")), "1")
                end
                dic1:setObject(CCString:create(tostring(self.cityname)), "2")
                showTip = LuaController:comFunc("getLang1", dic1):getCString()
                
                if string.len(showTip) > 0 then
                    local function confirmFun()
                        local pValue = self.cityUID .. "|" .. self.cityindex
                        self.ctrl:reqSendUseSkill(tostring(self.localData["id"]),0,pValue)
                        -- self:closeSelf()
                        self:comFunc("closeSelf", 0)
                    end
                    local fun = cc.CallFunc:create(confirmFun)
                    -- YesNoDialog:show(showTip,fun)
                    local dic1 = CCDictionary:create()
                    dic1:setObject(CCString:create(tostring(showTip)),"1")
                    dic1:setObject(fun,"2")
                    TemporaryViewNoticController:comFunc("YesNoDialog:show",dic1)
                end
            end
        end
    end
end
--print "KingRightsFindCityView__4"
function KingRightsFindCityView:refreshView()
    local dic1 = CCDictionary:create()
    self.m_hintText:setVisible(false)
    if self.localData ~= nil then
        if self.localData["name"] ~= nil then
            -- self.m_lblTitle:setString(LuaController:getLang(self.localData["name"]))
            dic1:setObject(CCString:create(tostring(self.localData["name"])), "1")
            self.m_lblTitle:setString(LuaController:comFunc("getLang", dic1):getCString())
        end
        if self.localData["effectType"] ~= nil then
            local skillType = tonumber(self.localData["effectType"])
            if skillType == 12 then -- 强制拆除
                self:showSearchByPoint(true)
                -- self.m_lblTitle1:setString(LuaController:getLang("146356"))
                dic1:setObject(CCString:create(tostring("146356")), "1")
                self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
            elseif skillType == 14 then -- 禁军令
                self:showSearchByPoint(true)
                -- self.m_lblTitle1:setString(LuaController:getLang("146357"))
                dic1:setObject(CCString:create(tostring("146357")), "1")
                self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
            elseif skillType == 15 then -- 给目标开罩
                self:showSearchByPoint(true)
                -- self.m_lblTitle1:setString(LuaController:getLang("146358"))
                dic1:setObject(CCString:create(tostring("146358")), "1")
                self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
            elseif skillType == 16 then -- 定位
                self:showSearchByPoint(false)
                -- self.m_lblTitle1:setString(LuaController:getLang("146371"))
                dic1:setObject(CCString:create(tostring("146371")), "1")
                self.m_lblTitle1:setString(LuaController:comFunc("getLang", dic1):getCString())
                self:showExistInfo()
            end
        end
    end
end
--print "KingRightsFindCityView__5"
function KingRightsFindCityView:showExistInfo()
    if self.serverData == nil then
        return
    end
    if self.serverData["cd"] == nil then
        return
    end
    if tonumber(self.serverData["cd"]) > 0 then
        local eT = tonumber(self.serverData["cd"]) / 1000
        -- local nT = GlobalData:shared():getTimeStamp()
        local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
        if eT > nT then
            self.m_searchNode:setVisible(false)
            local valueStr = cc.UserDefault:getInstance():getStringForKey("__kingrights__searchValue")
            --print("showExistInfo1",valueStr)
            if string.len(valueStr) > 0 then
                self.cityname = cc.UserDefault:getInstance():getStringForKey("__kingrights__searchName")
                --print("showExistInfo2",self.cityname)
                if string.len(self.cityname) > 0 then
                    local valueArr = string.split(valueStr,"|")
                    local valueLen = #valueArr
                    if valueLen >= 6 then
                        local checkET = string.format("%d",eT)
                        --print("showExistInfo3",valueArr[valueLen],checkET)
                        if valueArr[valueLen]  == checkET then
                            self.cityUID = tostring(valueArr[1])
                            self.cityindex = tonumber(valueArr[2])
                            self.cityPicVer = tonumber(valueArr[3])
                            self.cityPic = tostring(valueArr[4])
                            self.citylv = tonumber(valueArr[5])
                            --print("showExistInfo4",self.cityUID,self.cityindex,self.cityPicVer,self.cityPic,self.citylv)
                            self:updateCityNode()
                            self.m_sprNameCD:setVisible(true)
                            -- self.m_lblNameCD:setString(LuaController:getLang1("146373",LuaController:getSECLang(eT-nT)))
                            local dic = CCDictionary:create()
                            dic:setObject(CCInteger:create(tonumber(eT - nT)), "1")
                            local pStr1 = LuaController:comFunc("getSECLang", dic)
                            dic:setObject(CCString:create(tostring("146373")), "1")
                            dic:setObject(pStr1, "2")
                            self.m_lblNameCD:setString(LuaController:comFunc("getLang1", dic):getCString())
                            self.m_editBoxName:setVisible(false)
                        end
                    end
                end
            end
        end
    end
end
--print "KingRightsFindCityView__6"
function KingRightsFindCityView:showSearchByPoint(bShow)
    local function resaveLocalUIVal(strEventName,idx)
        if strEventName == "return" then
            if idx == 5 then
                if self.m_editBoxX == nil or self.m_editBoxY == nil then
                    return
                end
                if KingRightsUI ~= nil then
                    KingRightsUI[5] = {tonumber(self.m_editBoxX:getText()),tonumber(self.m_editBoxY:getText())}
                end
            -- elseif idx == 6 then
            --     if KingRightsUI ~= nil then
            --         if self.m_editBoxName ~= nil then
            --             KingRightsUI[6] = tostring(self.m_editBoxName:getText())
            --         end
            --     end
            end
        end
    end

    if bShow == true then
        -- self.m_hintText:setString(LuaController:getLang("146363"))
        local dic1 = CCDictionary:create()
        dic1:setObject(CCString:create(tostring("146363")), "1")
        self.m_hintText:setString(LuaController:comFunc("getLang", dic1):getCString())

        -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("confirm"))
        dic1:setObject(CCString:create(tostring("confirm")), "1")
        local pStr1 = LuaController:comFunc("getLang", dic1)
        local dic2 = CCDictionary:create()
        dic2:setObject(self.m_useBtn, "1")
        dic2:setObject(pStr1, "2")
        CCCommonUtilsForLua:comFunc("setButtonTitle", dic2)

        -- self.m_xLabel:setString(LuaController:getLang("108529"))
        dic1:setObject(CCString:create(tostring("108529")), "1")
        self.m_xLabel:setString(LuaController:comFunc("getLang", dic1):getCString())

        -- self.m_yLabel:setString(LuaController:getLang("108530"))
        dic1:setObject(CCString:create(tostring("108530")), "1")
        self.m_yLabel:setString(LuaController:comFunc("getLang", dic1):getCString())

        self.m_useBtn:setEnabled(false)
        self.m_cLayerLine:setVisible(false)
        self.m_pointTouchNode:setVisible(false)
        self.m_nodeCity:setVisible(false)
        local defaultX = nil
        local defaultY = nil
        if self.kingRightsUI[5] ~= nil then
            if self.kingRightsUI[5][1] ~= nil then
                defaultX = tonumber(self.kingRightsUI[5][1])
            end
            if self.kingRightsUI[5][2] ~= nil then
                defaultY = tonumber(self.kingRightsUI[5][2])
            end
        end
        local function editBoxXTextEventHandle(strEventName,pSender)
            resaveLocalUIVal(strEventName,5)
        end
        local xBoxSize = self.m_xNode:getContentSize()
        self.m_editBoxX = ccui.EditBox:create(xBoxSize, "kingrights_01_24.png",1)
        self.m_editBoxX:setFont("Helvetica",20)
        self.m_editBoxX:setPlaceholderFont("Helvetica",20)
        self.m_editBoxX:setFontColor(cc.c3b(96, 93, 91))
        self.m_editBoxX:setMaxLength(4)
        self.m_editBoxX:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
        self.m_editBoxX:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
        self.m_editBoxX:setPosition(xBoxSize.width*0.4,xBoxSize.height*0.5)
        self.m_editBoxX:registerScriptEditBoxHandler(editBoxXTextEventHandle)
        self.m_xNode:addChild(self.m_editBoxX,-1)
        if defaultX ~= nil then
            self.m_editBoxX:setText(tostring(defaultX))
        else
            self.m_editBoxX:setText("")
        end
        local function editBoxYTextEventHandle(strEventName,pSender)
            resaveLocalUIVal(strEventName,5)
        end
        local yBoxSize = self.m_yNode:getContentSize()
        self.m_editBoxY = ccui.EditBox:create(yBoxSize, "kingrights_01_24.png",1)
        self.m_editBoxY:setFont("Helvetica",20)
        self.m_editBoxY:setPlaceholderFont("Helvetica",20)
        self.m_editBoxY:setFontColor(cc.c3b(96, 93, 91))
        self.m_editBoxY:setMaxLength(4)
        self.m_editBoxY:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
        self.m_editBoxY:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
        self.m_editBoxY:setPosition(yBoxSize.width*0.4,yBoxSize.height*0.5)
        self.m_editBoxY:registerScriptEditBoxHandler(editBoxYTextEventHandle)
        self.m_yNode:addChild(self.m_editBoxY,-1)
        if defaultY ~= nil then
            self.m_editBoxY:setText(tostring(defaultY))
        else
            self.m_editBoxY:setText("")
        end
        self.m_spointNode:setVisible(true)
        self.m_snameNode:setVisible(false)
    else
        self.m_sprNameCD:setVisible(false)
        self.m_lblNameCD:setString("")
        -- CCCommonUtilsForLua:setButtonTitle(self.m_useBtn,LuaController:getLang("146360"))
        local dic1 = CCDictionary:create()
        dic1:setObject(CCString:create(tostring("146360")), "1")
        local pStr1 = LuaController:comFunc("getLang", dic1)
        local dic2 = CCDictionary:create()
        dic2:setObject(self.m_useBtn, "1")
        dic2:setObject(pStr1, "2")
        CCCommonUtilsForLua:comFunc("setButtonTitle", dic2)
        self.m_useBtn:setEnabled(false)
        -- self.m_hintText:setString(LuaController:getLang("146364"))
        local dic3 = CCDictionary:create()
        dic3:setObject(CCString:create(tostring("146364")), "1")
        self.m_hintText:setString(LuaController:comFunc("getLang", dic3):getCString())
        self.m_nodeCity:setVisible(false)
        self.m_cLayerLine:setVisible(true)
        self.m_pointTouchNode:setVisible(true)
        -- local function editBoxNameTextEventHandle(strEventName,pSender)
        --     resaveLocalUIVal(strEventName,5)
        -- end
        local nBoxSize = self.m_nNode:getContentSize()
        self.m_editBoxName = ccui.EditBox:create(nBoxSize, "kingrights_01_24.png",1)
        self.m_editBoxName:setFont("Helvetica",20)
        self.m_editBoxName:setPlaceholderFont("Helvetica",20)
        self.m_editBoxName:setFontColor(cc.c3b(96, 93, 91))
        self.m_editBoxName:setMaxLength(100)
        self.m_editBoxName:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
        self.m_editBoxName:setPosition(nBoxSize.width*0.4,nBoxSize.height*0.5)
        -- self.m_editBoxName:registerScriptEditBoxHandler(editBoxNameTextEventHandle)
        self.m_nNode:addChild(self.m_editBoxName,-1)
        self.m_spointNode:setVisible(false)
        self.m_snameNode:setVisible(true)
    end
end
--print "KingRightsFindCityView__7"
function KingRightsFindCityView:onTouchBegan(x, y)
    return true
end
--print "KingRightsFindCityView__8"
function KingRightsFindCityView:onTouchMoved(x, y)
end

function KingRightsFindCityView:onTouchEnded(x, y)
    --MyPrint("KingRightsFindCityView:onTouchEnded began")
    if self.m_nodeCity:isVisible() == true then
        if self.m_pointTouchNode:isVisible() == true then
            if nil ~= self.m_pointTouchNode:getParent() then
                local pos = self.m_pointTouchNode:getParent():convertToNodeSpace(cc.p(x,y))
                local rect = self.m_pointTouchNode:getBoundingBox()
                if cc.rectContainsPoint(rect,pos) == true then
                    --print("KingRightsFindCityView:touch[gotoPoint]")
                    self:gotoPoint()
                    return
                end
            end
        end
    end
    if self.m_searchNode:isVisible() == true then
        if nil ~= self.m_searchNode:getParent() then
            local pos = self.m_searchNode:getParent():convertToNodeSpace(cc.p(x,y))
            local rect = self.m_searchNode:getBoundingBox()
            if cc.rectContainsPoint(rect,pos) == true then
                --print("KingRightsFindCityView:touch[Search]")
                self:toSearch()
                return
            end
        end
    end

    if nil ~= self.m_touchNode:getParent() then
        local pos = self.m_touchNode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = self.m_touchNode:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == false then
            --print("KingRightsFindCityView:touch[outside]")
            -- self:closeSelf()
            self:comFunc("closeSelf", 0)
            return
        end
    end
    --print("KingRightsFindCityView:onTouchEnded")
end
--print "KingRightsFindCityView__10"
function KingRightsFindCityView:gotoPoint()
    if self.cityindex ~= nil then
        -- LuaController:gotoWorldTile(self.cityindex)
        local dic1 = CCDictionary:create()
        dic1:setObject(CCInteger:create(tonumber(self.cityindex)), "1")
        LuaController:comFunc("gotoWorldTile", dic1)
        -- self:closeSelf()
        self:comFunc("closeSelf", 0)
    end
end
--print "KingRightsFindCityView__11"
function KingRightsFindCityView:toSearch()
    --MyPrint("toSearch")
    if self.waitingface ~= nil then
        return
    end

    local searchtype = ""
    local searchVal = ""
    if self.m_spointNode:isVisible() == true then
        if self.m_editBoxX ~= nil then
            if self.m_editBoxY ~= nil then
                if string.len(self.m_editBoxX:getText()) > 0 then
                    if string.len(self.m_editBoxY:getText()) > 0 then
                        searchtype = "pointId"
                        local posX = tonumber(self.m_editBoxX:getText())
                        local posY = tonumber(self.m_editBoxY:getText())
                        --MyPrint("posX:", posX, " posY:", posY)
                        -- local cIndex = WorldController:getIndexByPoint(cc.p(posX,posY))
                        -- local dic1 = CCDictionary:create()
                        -- dic1:setObject(CCString:create(tostring(posX)), "x")
                        -- dic1:setObject(CCString:create(tostring(posY)), "y")

                        if nil == posX or nil == posY then
                            return 
                        end

                        local arr = CCArray:create()
                        arr:addObject(CCFloat:create(tonumber(posX)))
                        arr:addObject(CCFloat:create(tonumber(posY)))

                        local dic2 = CCDictionary:create()
                        dic2:setObject(arr, "1")
                        local cIndex = tonumber(WorldController:comFunc("getIndexByPoint", dic2):getCString())
                        --MyPrint("cIndex", cIndex)
                        if cIndex > 0 then
                            searchVal = tostring(cIndex)
                        end
                    end
                end
            end
        end
    elseif self.m_snameNode:isVisible() == true then
        if self.m_editBoxName ~= nil then
            searchtype = "name"
            searchVal = tostring(self.m_editBoxName:getText())
        end
    end
    --MyPrint("searchtype:", searchtype)
    --MyPrint("searchVal:", searchVal)
    if string.len(searchtype) > 0 then 
        if string.len(searchVal) > 0 then
            local size = self.m_touchNode:getContentSize()
            size.height = size.height + 50
            -- self.waitingface = WaitInterface:show(self.m_touchNode, cc.p(size.width/2,(size.height/2-25)), size, 64, 0)
            -- local dic1 = CCDictionary:create()
            -- dic1:setObject(self.m_touchNode, "1")
            -- local pArr = CCArray:create()
            -- pArr:addObject(CCFloat:create(size.width / 2))
            -- pArr:addObject(CCFloat:create(size.height / 2))
            -- dic1:setObject(pArr, "2")
            -- local pSizeArr = CCArray:create()
            -- pSizeArr:addObject(CCFloat:create(size.width))
            -- pSizeArr:addObject(CCFloat:create(size.height))
            -- dic1:setObject(pSizeArr, "3")
            -- self.waitingface = TemporaryViewNoticController:comFunc("WaitInterface:show", dic1)
            self.waitingface = 1
            self.cmdType = searchtype
            self.cmdValue = searchVal

            local ccdict = CCDictionary:create()
            ccdict:setObject(CCString:create(tostring(searchtype)),"type")
            ccdict:setObject(CCString:create(tostring(searchVal)),"value")
            local cSid = self.ctrl:getKingRightsInCurrentServerId()
            if cSid ~= nil then
              ccdict:setObject(CCString:create(tostring(cSid)),"serverid")
            end
            -- LuaController:getInstance():sendCMD("king.skill.search.user",ccdict)
            local dic2 = CCDictionary:create()
            dic2:setObject(CCString:create(tostring("king.skill.search.user")), "1")
            dic2:setObject(ccdict, "2")
            LuaController:comFunc("sendCMD", dic2)
            return
        end
    end

end
--print "KingRightsFindCityView__12"
function KingRightsFindCityView:onExit()
    --MyPrint("KingRightsFindCityView:onExit")
    local chechV = "2.0.13"
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(self.rootPath .. "/resources/" , "kingrights")
            releaseLuaResourceForAndroid(cc.FileUtils:getInstance():getWritablePath() .. "dresource/","HeadIcon")
        else
            releaseLuaResource(self.rootPath .. "/resources/kingrights")
            releaseLuaResource(cc.FileUtils:getInstance():getWritablePath() .. "dresource/HeadIcon")
        end
    end
    -- CCLoadSprite:doResourceByWorldIndex(4,false)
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
    if nil ~= self.m_editBoxX then
        self.m_editBoxX:unregisterScriptEditBoxHandler()
    end
    if nil ~= self.m_editBoxY then
        self.m_editBoxY:unregisterScriptEditBoxHandler()
    end
    if nil ~= self.m_headImgNode then
        local imgRef = tolua.cast(self.m_headImgNode,"cc.Ref")
        if imgRef ~= nil then
          imgRef:release()
        end
    end
    -- if nil ~= self.m_editBoxName then
    --     self.m_editBoxName:unregisterScriptEditBoxHandler()
    -- end
end
--print "KingRightsFindCityView__13"
function KingRightsFindCityView:updateCityNode()
    --print("updateCityNode1")
    if string.len(self.cityname) > 0 then
        self.m_lblCityName:setString(self.cityname)
    else
        self.m_lblCityName:setString("")
    end
    --print("updateCityNode2")   
    self.m_nodeCityPic:removeAllChildren(true)
    -- if CCCommonUtilsForLua:isUseCustomPic(self.cityPicVer) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCInteger:create(tonumber(self.cityPicVer)), "1")
    if CCCommonUtilsForLua:comFunc("isUseCustomPic", dic1):getValue() == true then
        -- self.m_headImgNode:initHeadImgUrl2(self.m_nodeCityPic, CCCommonUtilsForLua:getCustomPicUrl(self.cityUID, self.cityPicVer), 1.0, 100, true)
        local dic1 = CCDictionary:create()
        dic1:setObject(self.m_nodeCityPic, "1")
        local dic2 = CCDictionary:create()
        dic2:setObject(CCString:create(tostring(self.cityUID)), "1")
        dic2:setObject(CCInteger:create(tonumber(self.cityPicVer)), "2")
        local pStr1 = CCCommonUtilsForLua:comFunc("getCustomPicUrl", dic2)
        dic1:setObject(pStr1, "2")
        dic1:setObject(CCFloat:create(1), "3")
        dic1:setObject(CCFloat:create(100), "4")
        dic1:setObject(CCBool:create(true), "5")
        self.m_headImgNode = tolua.cast(self.m_headImgNode, "HFHeadImgNode")
        self.m_headImgNode:comFunc("initHeadImgUrl2", dic1)
    else
        --print("updateCityNode3") 
        local pic = nil
        if string.len(self.cityPic) == 0 then
            -- pic = CCLoadSprite:createSprite("guidePlayerIcon.png")
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring("guidePlayerIcon.png")), "1")
            pic = CCLoadSprite:comFunc("createSprite", dic1)
        else
            local mpic = self.cityPic .. ".png"
            -- pic = CCLoadSprite:createSprite(mpic,7)
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring(mpic)), "1")
            dic1:setObject(CCInteger:create(7), "2")
            pic = CCLoadSprite:comFunc("createSprite", dic1)
        end
        --print("updateCityNode4") 
        if pic ~= nil then
            -- CCCommonUtilsForLua:setSpriteMaxSize(pic, 100)
            local dic1 = CCDictionary:create()
            dic1:setObject(pic, "1")
            dic1:setObject(CCInteger:create(100), "2")
            CCCommonUtilsForLua:comFunc("setSpriteMaxSize", dic1)
            self.m_nodeCityPic:addChild(pic)
        end
    end
    if self.citylv > 0 then
        --print("updateCityNode5") 
        if self.m_cLayerLine:isVisible() == false then
            --print("updateCityNode6") 
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring("105249")), "1")
            local lang = LuaController:comFunc("getLang", dic1):getCString()
            if self.citylv > 30 then
                local dic2 = CCDictionary:create()
                dic2:setObject(CCString:create(tostring("160001")), "1")    --160001=荣耀
                local lang2 = LuaController:comFunc("getLang", dic2):getCString()
                self.m_lblCityLv:setString(lang .. lang2 .. tostring(self.citylv - 30))

            else
                self.m_lblCityLv:setString(lang .. tostring(self.citylv))
            end
            -- self.m_lblCityLv:setString(LuaController:getLang("105249") .. tostring(self.citylv))
            self.m_nodeCity:setVisible(true)
            self.m_useBtn:setEnabled(true)
            self.m_hintText:setVisible(false)
        else
            --print("updateCityNode7") 
            if self.cityindex ~= nil then
                --print("updateCityNode8") 
                -- local showPoint = WorldController:getPointByIndex(self.cityindex)
                local dic1 = CCDictionary:create()
                dic1:setObject(CCInteger:create(tonumber(self.cityindex)), "1")
                local pArr1 = WorldController:comFunc("getPointByIndex", dic1)
                local showPoint = cc.p(0, 0)
                if nil ~= pArr1 and pArr1:count() > 1 then
                    local pFloat1 = tolua.cast(pArr1:objectAtIndex(0), "CCFloat")
                    showPoint.x = pFloat1:getValue()
                    local pFloat2 = tolua.cast(pArr1:objectAtIndex(1), "CCFloat")
                    showPoint.y = pFloat2:getValue()
                end 

                self.m_lblCityLv:setString(tostring(showPoint.x) .. "," .. tostring(showPoint.y))
                self.m_cLayerLine:setContentSize(cc.size(self.m_lblCityLv:getContentSize().width + 10,2))
                self.m_cLayerLine:setPositionX(self.m_lblCityLv:getPositionX() - 5)
                self.m_nodeCity:setVisible(true)
                self.m_useBtn:setEnabled(true)
                self.m_hintText:setVisible(false)
            else
                --print("updateCityNode9") 
                self.m_nodeCity:setVisible(false)
                self.m_hintText:setVisible(true)
                self.m_nodeCity:setVisible(false)
                self.m_useBtn:setEnabled(false)
            end
        end
    else
        --print("updateCityNode10") 
        self.m_nodeCity:setVisible(false)
        self.m_hintText:setVisible(true)
        self.m_nodeCity:setVisible(false)
        self.m_useBtn:setEnabled(false)
    end
    --print("updateCityNode11") 
end
--print "KingRightsFindCityView__14"
function KingRightsFindCityView:CMDCallbackForLua(cmdname,data)
    local function setLocalProperty(sTable,props,propl,lt)
        if sTable[props] ~= nil then
            if lt == "string" then
                self[propl] = tostring(sTable[props])
            elseif lt == "int" then
                self[propl] = tonumber(sTable[props])
            end
        else
            if lt == "string" then
                self[propl] = ""
            elseif lt == "int" then
                self[propl] = 0
            end
        end
    end

    if cmdname == "king.skill.search.user" then
        -- local ref = tolua.cast(data,"cc.Ref")
        -- local searchParams = LuaController:getInstance():getDicLuaData(ref)
        --print("king.skill.search.user   back/....")
        local searchParams = dictToLuaTable(data)
        --print("searchParams")
        dump(searchParams)
        --print("searchParams end")
        if tostring(searchParams["type"]) == self.cmdType then
            if tostring(searchParams["value"]) == self.cmdValue then
                if self.cmdType == "name" then
                    if searchParams["pointId"] ~= nil then
                        if tonumber(searchParams["pointId"]) == 1 then
                            self.ctrl:reqSendUseSkill(tostring(self.localData["id"]),0,self.cmdValue)
                        end
                      return
                    end
                end

                --print "self.waitingface:"
                --print(self.waitingface)
                if self.waitingface ~= nil then
                    -- print "self.waitingface ~= nil"
                    -- -- self.waitingface:remove()
                    -- local waitingface = tolua.cast(self.waitingface, "WaitInterface")
                    -- local dic2 = CCDictionary:create()
                    -- dic2:setObject(self.waitingface, "1")
                    -- TemporaryViewNoticController:comFunc("WaitInterface:remove", dic2)
                    -- self.waitingface = nil

                    self.waitingface = nil
                end
                setLocalProperty(searchParams,"uid","cityUID","string")
                setLocalProperty(searchParams,"name","cityname","string")
                setLocalProperty(searchParams,"pic","cityPic","string")
                setLocalProperty(searchParams,"picVer","cityPicVer","int")
                setLocalProperty(searchParams,"pointId","cityindex","int")
                setLocalProperty(searchParams,"cityLv","citylv","int")
                self:updateCityNode()
                -- CCSafeNotificationCenter:sharedNotificationCenter():postNotification("kingrights.data.update")
                local dic1 = CCDictionary:create()
                dic1:setObject(CCString:create(tostring("kingrights.data.update")), "1")
                CCSafeNotificationCenter:comFunc("postNotification", dic1)
            end
        end
    elseif cmdname == "skill.king.use" then
        --print "1"
        if self.cmdType == "name" then
            -- local searchValue1 = LuaController:getInstance():getDicLuaData(tolua.cast(data,"cc.Ref"))
            --print "2"
            local searchValue1 = dictToLuaTable(data)
            local searchValue = {}
            if searchValue1 ~= nil then
                searchValue = searchValue1["result"]
            end
            local eT = 0
            local kingRightData = self.ctrl:getKingRightsData()
            local kssnTbl = kingRightData.kssn
            if kssnTbl ~= nil and kssnTbl[self.localData["id"]] ~= nil then
                self.serverData = kssnTbl[self.localData["id"]]
                 if atoi(self.serverData["cd"]) > 0 then
                    eT = atoi(self.serverData["cd"]) / 1000
                    local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                    if eT > nT then
                        self.m_sprNameCD:setVisible(true)
                        local dic1 = CCDictionary:create()
                        dic1:setObject(CCInteger:create(tonumber(eT - nT)), "1")
                        local pStr1 = LuaController:comFunc("getSECLang", dic1)
                        dic1:setObject(CCString:create(tostring("146373")), "1")
                        dic1:setObject(pStr1, "2")
                        self.m_lblNameCD:setString(LuaController:comFunc("getLang1", dic1):getCString())
                    else
                        eT = 0
                    end
                end
            end

            self.m_editBoxName:setVisible(false)
            self.m_searchNode:setVisible(false)
            setLocalProperty(searchValue,"name","cityname","string")
            if self.cityname == self.cmdValue then
                --print "12"
                setLocalProperty(searchValue,"uid","cityUID","string")
                setLocalProperty(searchValue,"pic","cityPic","string")
                setLocalProperty(searchValue,"picVer","cityPicVer","int")
                setLocalProperty(searchValue,"pointId","cityindex","int")
                setLocalProperty(searchValue,"cityLv","citylv","int")
                -- saveData
                if eT > 0 then
                    --print "13"
                    cc.UserDefault:getInstance():setStringForKey("__kingrights__searchName",self.cityname)
                    local saveValue =  tostring(self.cityUID) .. "|".. tostring(self.cityindex) .. "|" .. tostring(self.cityPicVer) .. "|" .. tostring(self.cityPic) .. "|" .. tostring(self.citylv) .. "|" .. string.format("%d",eT)
                    cc.UserDefault:getInstance():setStringForKey("__kingrights__searchValue", saveValue)
                    cc.UserDefault:getInstance():flush()
                end
                self:updateCityNode()
            end
            if self.waitingface ~= nil then
                --print "14"
                -- -- self.waitingface:remove()
                -- local dic2 = CCDictionary:create()
                -- dic2:setObject(self.waitingface, "1")
                -- TemporaryViewNoticController:comFunc("WaitInterface:remove", dic2)
                -- self.waitingface = nil
                self.waitingface = nil
            end
            -- CCSafeNotificationCenter:sharedNotificationCenter():postNotification("kingrights.data.update")
            --print "15"
            local dic1 = CCDictionary:create()
            dic1:setObject(CCString:create(tostring("kingrights.data.update")), "1")
            CCSafeNotificationCenter:comFunc("postNotification", dic1)
            --print "16"
        end
    end
end
--print "KingRightsFindCityView__15"
function KingRightsFindCityView:NotificationCallbackForLua(cmdname)
    -- body
    --print("KingRightsFindCityView:NotificationCallbackForLua")
end
function KingRightsFindCityView:NotificationCallbackForLuaWithParams(cmdname,object)
    -- body
    --print("KingRightsFindCityView:NotificationCallbackForLuaWithParams")
end

return KingRightsFindCityView