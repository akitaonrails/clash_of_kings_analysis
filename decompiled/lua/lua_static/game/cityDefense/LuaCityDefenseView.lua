LuaCityDefenseView = class("LuaCityDefenseView",
    function()
        return PopupBaseView:create()
    end
)
LuaCityDefenseView.__index = LuaCityDefenseView

local CITYDEFENSE_GETDATA = "citydefense_getdata"
local FUN_BUILD_WALL_ID = 419000001
local MSG_SHOW_CITY_FIRE  = "msg_show_city_fire"
-------------------------------------------- BuyCityDefCommand Start --------------------------------------------
local BUY_DEFENSE_COMMAND = "buy.citydef"
local BUY_DEFENSE_CALLBACK = "buy_defense_callback"
local BuyCityDefCommand = class("BuyCityDefCommand", LuaCommandBase)

function BuyCityDefCommand.create()
    local ret = BuyCityDefCommand.new()
    ret:initWithName(BUY_DEFENSE_COMMAND)
    return ret
end

function BuyCityDefCommand:handleReceive(dict)
    MyPrint("BuyCityDefCommand handleReceive")

    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= BUY_DEFENSE_COMMAND then
        MyPrint("BuyCityDefCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("BuyCityDefCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"BuyCityDefCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", BUY_DEFENSE_CALLBACK, params)
    return true
end
-------------------------------------------- BuyCityDefCommand End --------------------------------------------
-------------------------------------------- AddDefenseCommand Start --------------------------------------------
local ADD_DEFENSE_COMMAND = "world.user.rcd"
local ADD_DEFENSE_CALLBACK = "add_defense_callback"
local AddDefenseCommand = class("AddDefenseCommand", LuaCommandBase)

function AddDefenseCommand.create()
    local ret = AddDefenseCommand.new()
    ret:initWithName(ADD_DEFENSE_COMMAND)
    return ret
end

function AddDefenseCommand:handleReceive(dict)
    MyPrint("AddDefenseCommand handleReceive")

    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= ADD_DEFENSE_COMMAND then
        MyPrint("AddDefenseCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("AddDefenseCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"AddDefenseCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", ADD_DEFENSE_CALLBACK, params)
    return true
end
-------------------------------------------- AddDefenseCommand End --------------------------------------------
-------------------------------------------- LuaCityDefenseView begin --------------------------------------------

function LuaCityDefenseView:create(dict)
    local view = LuaCityDefenseView.new()
    if view:initView(dict["itemId"]) == false then
        return false
    end

    PopupViewController:addPopupInView(view, false)
    return true
end

function LuaCityDefenseView:initView(itemId)
    if self:init(true, 0) == false then
        -- print("LuaCityDefenseView init error")
        return false    
    end
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    self:setHDPanelFlag(true)
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/CityDefenseViewForLua.ccbi"
    if self.m_bIsPad then
        ccbiURL = "hdccbi/CityDefenseViewForLua.ccbi"
    end    
    self.nodeccb = CCBReaderLoad(ccbiURL,proxy,self)
    if self.nodeccb == nil then
        -- print("LuaCityDefenseView loadccb error")
        return false
    end
    self:addChild(self.nodeccb)
    local winSize = getWinSize()
    self:setContentSize(winSize)
    local addHeight = self:call("getExtendHeight")
    MyPrint("LuaCityDefenseView: addHeight is "..tostring(addHeight))
    -- self.m_buildBG:setPositionY(self.m_buildBG:getPositionY() - addHeight)
    self.m_buildBG:setContentSize(CCSize(self.m_buildBG:getContentSize().width, self.m_buildBG:getContentSize().height + addHeight))
    self.m_mainNode:setPositionY(self.m_mainNode:getPositionY() + addHeight)
    self.m_bNode:setPositionY(self.m_bNode:getPositionY() - addHeight)
    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setPositionY(layer:getPositionY() - addHeight)
    self:addChild(layer,-999)

    -- self.m_buildBG:setPositionY(-800)
    --事件
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.nodeccb:registerScriptHandler(onNodeEvent)
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        
        -- print("LuaCityDefenseView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self = tolua.cast(self,"PopupBaseView")
    self.m_statusTxt:setString(getLang("102335"))
    self.m_fullbar:setVisible(false)
    self.m_defMsgLabel:setString(getLang("102341"))
    self.m_defLabel:setString(getLang("102303"))
    self:setTitleName(getLang("102206"))     
    MyPrint("LuaCityDefenseView:initView : " .. itemId)
    self.m_itemId = itemId
    self.m_parVec = {} --vector<CCParticleBatchNode*> 
    self.m_st = 0
    local per = 0
    for i=1,4 do
        local particle = ParticleController:call("createParticle", "UiFire_"..tostring(i))
        self.m_fireNode1:addChild(particle)
        local particle1 = ParticleController:call("createParticle", "UiFire_"..tostring(i))
        self.m_fireNode2:addChild(particle1)
    end
    local effect = CCCommonUtilsForLua:call("getEffectValueByNum", 122) * 1.0 / 100
    if tonumber(effect) ~= 0 and tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0")) ~= 0 then
        per = tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0")) * 60 * 2 / 
        (tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0")) * ( 1  + effect))
    end    
    local temp = getLang("102337","1",string.format("%.1f",per))
    self.m_statusDesc:setString(temp)
    self.m_fireLabel:setString(getLang("102339"))
    fitMarqueeStyle(self.m_fireLabel)
    temp = string.format("%.1f",GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_2"))
    self.m_defLabel:setString(temp)    
    self.m_timeTxt:setString(getLang("102336"))
    temp = getLang("102338","")
    self.m_timeDesc:setString(temp)
    self.m_fuFeiBtnTxt:setString(getLang("102340"))
    temp = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_3")
    self.m_fuFeiValue:setString(temp)

    --是否在霸主战场
    local crossThroneManager = require("game.crossThrone.CrossThroneManager")
    --跨服王座战战争区域不然灭火
    self.isDespot = crossThroneManager:isDespotServer() or false
    self.isInBattleZone = crossThroneManager:isInDespotBattleZone() or false
    if self.isDespot then
        crossThroneManager:requestDefenseData()
    end

    self:onEnterFrame(0)
end

function LuaCityDefenseView:onEnter()
    local function onAddDataCB( ref )
        MyPrint("onAddDataCB")
        if ref == nil then
            MyPrint("LuaCityDefenseView getDataCB is nil")
            return
        end
        self:parseAddInfo(ref)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onAddDataCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, ADD_DEFENSE_CALLBACK)
    local function onBuyDataCB( ref )
        MyPrint("onBuyDataCB")
        if ref == nil then
            MyPrint("LuaCityDefenseView getDataCB is nil")
            return
        end
        self:parseInfo(ref)
    end
    local handler2 = t:registerHandler(onBuyDataCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, BUY_DEFENSE_CALLBACK)

    local function onCsDataCB( ref )
        MyPrint("onCsDataCB")
        if ref == nil then
            MyPrint("LuaCityDefenseView onCsDataCB is nil")
            return
        end
        self:parseCsInfo(ref)
    end
    local handler3 = t:registerHandler(onCsDataCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, "crossthrone.defense")

    self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1.0, false)
end

function LuaCityDefenseView:onExit()
    self.m_smokeNode:removeAllChildren()
    self.m_parVec = {}
    CCSafeNotificationCenter:unregisterScriptObserver(self, ADD_DEFENSE_CALLBACK)
    CCSafeNotificationCenter:unregisterScriptObserver(self, BUY_DEFENSE_CALLBACK)
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crossthrone.defense")
    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
end

function LuaCityDefenseView:parseAddInfo(ref)
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    dump(tbl,"LuaCityDefenseView parseAddInfo tbl")
    if tbl.cityDefValue then
        GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(tbl.cityDefValue))
    end
    if tbl.lastCityDefTime then
        GlobalData:call("shared"):setProperty("cityLastUpdateDefenseStamp", tonumber(tbl.lastCityDefTime))
        GlobalData:call("shared"):setProperty("cityStartFireStamp", WorldController:call("getInstance"):call("getTime"))
    end
    if tbl.recover then
        local recoverStr = tbl.recover
        if recoverStr == "isBlackLand" then
            QueueController:call("getInstance"):setProperty("autoRepairWall_isBlackLand",true)
        end
    end
    self:onEnterFrame(0.0)
end

function LuaCityDefenseView:parseInfo(ref)
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    dump(tbl,"LuaCityDefenseView parseInfo tbl")
    if tbl.cityDef then
        GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(tbl.cityDef))
    else
        GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(self.m_cityDefenseVal))
    end
    if tbl.lastCityDefTime then
        GlobalData:call("shared"):setProperty("cityLastUpdateDefenseStamp", tonumber(tbl.lastCityDefTime))
    end
    GlobalData:call("shared"):setProperty("cityStartFireStamp", WorldController:call("getInstance"):call("getTime"))
    GlobalData:call("shared"):setProperty("cityFireStamp", WorldController:call("getInstance"):call("getTime"))
    
    self:onEnterFrame(0.0)
    CCSafeNotificationCenter:call("postNotification", MSG_SHOW_CITY_FIRE)
end

function LuaCityDefenseView:parseCsInfo(ref)
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    dump(tbl,"LuaCityDefenseView parseCsInfo tbl")
    self.fireRate = math.ceil(tonumber(tbl.fireRate) or 0)
    local fireStateEnd = tonumber(tbl.fireStateEnd) or 0
    self.fireStateEnd = fireStateEnd * 1000
    self.csDefenseVal = tonumber(tbl.cityDefenseVal) or 0
    GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(tbl.cityDefenseVal))
    GlobalData:call("shared"):setProperty("cityFireStamp", tonumber(tbl.cityFireStamp) * 1000)
    
    self:onEnterFrame(0.0)
    CCSafeNotificationCenter:call("postNotification", MSG_SHOW_CITY_FIRE)
end

function LuaCityDefenseView:onHelpClick(  )
    local view = TipsView:call("create", getLang("102333"), 0)
    PopupViewController:addPopupView(view)
end

function LuaCityDefenseView:onClickAddDefense( )
    self.m_defBtn:setEnabled(false)    
    local addCMD = AddDefenseCommand.create()
    addCMD:send()
    --AdjustII:RecoverCityDef
    sendAdjustStatistic("RecoverCityDef")
end

function LuaCityDefenseView:onFuFeiClick(  )    
    local function fuFeiHandle()
        self:fuFeiHandle()
    end
    YesNoDialog:call("showButtonAndGold", getLang("102334"), cc.CallFunc:create(fuFeiHandle), getLang("102340"), tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_3")))
end

function LuaCityDefenseView:fuFeiHandle( )
    if tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_3")) > tonumber(GlobalData:call("getPlayerInfo"):getProperty("gold")) then
        YesNoDialog:call("gotoPayTips")
        return
    end
    self.m_fufeiBtn:setEnabled(false)    
    local buyCMD = BuyCityDefCommand.create()
    buyCMD:send()
end

function LuaCityDefenseView:addParticleToBatch( particle )
    local batchCount = table.getn(self.m_parVec)
    while (batchCount >= 0) do
        local batch = self.m_parVec[batchCount + 1]
        if batch then
            local batchBlend = batch:getBlendFunc()
            local particleBlend = particle:getBlendFunc()
            if batchBlend.src == particleBlend.src and batchBlend.dst == particleBlend.dst then
                batch:addChild(particle)
                return
            end
        end
        batchCount = batchCount - 1
    end
    local newBatch = ParticleController:call("createParticleBatch")
    self.m_smokeNode:addChild(newBatch)
    newBatch:addChild(particle)
    table.insert (self.m_parVec,newBatch)
end

function LuaCityDefenseView:changeST( type )
    if type == 1 and self.m_st ~= type then
        self.m_st = type
        if tonumber(GlobalData:call("shared"):getProperty("cityTileCountry")) == GridType.NEUTRALLY then
            local particle1 = ParticleController:call("createParticle", "BrokenCityUIFire_1")
            particle1:setPosition(ccp(-260, 0))
            self:addParticleToBatch(particle1)
            local particle2 = ParticleController:call("createParticle", "BrokenCityUIFire_1")
            particle2:setPosition(ccp(260, 0))
            self:addParticleToBatch(particle2)
            local particle3 = ParticleController:call("createParticle", "BrokenCityUIFire_2")
            particle3:setPosition(ccp(0, 0))
            self:addParticleToBatch(particle3)
            local particle4 = ParticleController:call("createParticle", "BrokenCityUIFire_3")
            particle4:setPosition(ccp(0, 0))
            self:addParticleToBatch(particle4)
            local particle5 = ParticleController:call("createParticle", "BrokenCityUIFire_4")
            particle5:setPosition(ccp(0, 0))
            self:addParticleToBatch(particle5)
        else
            local tmp_ptArray = {{0,-10},{90,100},{-150,50},{-50,160}}
            local fireName = "WarFire_"
            for i=1,#tmp_ptArray do
                for j=1,5 do
                    local particle = ParticleController:call("createParticle", fireName..j)
                    particle:setPosition(ccp(tmp_ptArray[i][1],tmp_ptArray[i][2]))
                    self:addParticleToBatch(particle)
                end
            end
        end
    elseif type == 0 and self.m_st ~= type then
        self.m_smokeNode:removeAllChildren()
        self.m_parVec = {}
    end
end

function LuaCityDefenseView:onEnterFrame( dt )
    local effect = CCCommonUtilsForLua:call("getEffectValueByNum", 122) * 1.0 / 100
    local fireRate = 0
    if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE 
            or tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE_GLOBAL  then
        fireRate = ActivityController:call("getInstance"):getProperty("wa_fire_k1")
    elseif tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_BATTLE_FIELD then
        fireRate = ActivityController:call("getInstance"):getProperty("wb_fire_k1")
    elseif tonumber(GlobalData:call("shared"):getProperty("cityTileCountry")) == GridType.NEUTRALLY then
        fireRate = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_2") 
    else
        local index = WorldController:call("getInstance"):call("getSelfCityIndex")
        fireRate = WorldBossController:call("getInstance"):call("getCityFireRate",index)
        if fireRate == 0 then
            fireRate = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0") * (1 + effect)
        end
    end
    fireRate = math.floor(fireRate)
    local now = WorldController:call("getInstance"):call("getTime")
    local fix = 0
    if tonumber(GlobalData:call("shared"):getProperty("cityStartFireStamp")) < tonumber(GlobalData:call("shared"):getProperty("cityFireStamp")) then
        local start = math.min(now,GlobalData:call("shared"):getProperty("cityFireStamp"))
        local duration = start - GlobalData:call("shared"):getProperty("cityStartFireStamp")
        fix = duration * fireRate / 3600000.0
    end
    fix = math.floor(fix)
    local lastUpdate = GlobalData:call("shared"):getProperty("cityLastUpdateDefenseStamp")
    local delay = GlobalData:call("shared"):getProperty("cityUpdateDefenseDelayMin") * 60000.0
    if now > lastUpdate + delay then
        self.m_defBtn:setEnabled(true)
        self.m_fireLabel:setString(getLang("102339"))
        local temp = tostring(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_2"))
        self.m_defLabel:setString(temp)
        CCCommonUtilsForLua:setButtonTitle(self.m_defBtn, "")
    else
        self.m_defBtn:setEnabled(false)
        local tmpTime = math.floor(((lastUpdate + delay) - now) / 1000)
        CCCommonUtilsForLua:setButtonTitle(self.m_defBtn, format_time(tmpTime))
        self.m_fireLabel:setString("")
        self.m_defLabel:setString("")
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_WALL_ID)
    local cityDefMax = math.floor(buildInfo:getProperty("para2") + CCCommonUtilsForLua:call("getEffectValueByNum",125))
    local cityDefFix = GlobalData:call("shared"):getProperty("cityDefenseVal") - fix
    if now >= GlobalData:call("shared"):getProperty("cityFireStamp") then
        cityDefFix = GlobalData:call("shared"):getProperty("cityDefenseVal")
    end
    cityDefFix = math.floor(cityDefFix)
    if self.isDespot and self.csDefenseVal and now < GlobalData:call("shared"):getProperty("cityFireStamp") then
        self.csDefenseVal = self.csDefenseVal - self.fireRate
        cityDefFix = (self.csDefenseVal > 0) and self.csDefenseVal or 0
    end
    self.m_cityDefenseVal = cityDefFix
    self.m_fufeiBtn:setEnabled(false)
    self.m_middleNode:setVisible(false)
    if cityDefFix >= cityDefMax then
        self:changeST(0)
        self.m_fullbar:setVisible(true)
        self.m_defBtn:setVisible(false)
        self.m_defBtn:setEnabled(false)
        self.m_defMsgLabel:setString("")
        self.m_fullTip:setString(getLang("102331")) 
        self.m_defLabel:setVisible(true)
    else 
        self.m_defBtn:setVisible(true)
        self.m_middleNode:setVisible(true)
        self.m_fullbar:setVisible(false)
        self.m_fullTip:setString("")

        if now < GlobalData:call("shared"):getProperty("cityFireStamp") then
            self:changeST(1)
            self.m_fufeiBtn:setEnabled(true)
            self.m_defMsgLabel:setString(getLang("102332"))            
            local dt = (GlobalData:call("shared"):getProperty("cityFireStamp") - now) / 1000
            local timestr = ""
            local timedt = 0
            if dt>=24*60*60 then
                timedt = math.floor(dt/(24*60*60))
                timestr = tostring(timedt)
                timestr = timestr..getLang("105592")
            elseif dt>=60*60 then
                timedt = math.floor(dt/(60*60))
                timestr = tostring(timedt)
                timestr = timestr..getLang("105591")
            elseif dt>=60 then
                timedt = math.floor(dt/60)
                timestr = tostring(timedt)
                timestr = timestr..getLang("105590")
            else
                timestr ="1"
                timestr = timestr..getLang("105590")
            end
        
            local str = getLang("102335")
            self.m_statusTxt:setString(getLang("102335"))
            local temp = ""
            local per = 0
            if effect > 0.001 or effect < -0.001 then
                if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE
                        or tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                    local rate = math.floor(ActivityController:call("getInstance"):getProperty("wa_fire_k1"))
                    local perRate = math.floor(rate/3600)
                    temp = getLang("102337",tostring(perRate),"1")
                elseif tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_BATTLE_FIELD then
                    local rate = math.floor(ActivityController:call("getInstance"):getProperty("wb_fire_k1"))
                    local perRate = math.floor(rate/3600)
                    temp = getLang("102337",tostring(perRate),"1")
                elseif tonumber(GlobalData:call("shared"):getProperty("cityTileCountry")) == GridType.NEUTRALLY then
                    if tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0")) ~=0 then
                        per = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_2") / (GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0") * 60 * 2 * effect)
                    end
                    temp = getLang("102337",tostring(per),"1")
                else
                    local index = WorldController:call("getInstance"):call("getSelfCityIndex")
                    local bossRate = math.floor(WorldBossController:call("getInstance"):call("getCityFireRate",index))
                    if bossRate > 0 then
                        local perRate = math.floor(bossRate / 3600)
                        temp = getLang("102337",tostring(perRate),"1")
                    elseif GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0") ~= 0 and effect ~= 0 then
                        per = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0") * 60 * 2 / (GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0") *  ( 1 + effect))
                        temp = getLang("102337","1",string.format("%.1f",per))
                    end
                end
            else 
                if tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE 
                        or tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                    local rate = math.floor(ActivityController:call("getInstance"):getProperty("wa_fire_k1"))
                    local perRate = math.floor(rate/3600)
                    temp = getLang("102337",tostring(perRate),"1")
                elseif tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_BATTLE_FIELD then
                    local rate = math.floor(ActivityController:call("getInstance"):getProperty("wb_fire_k1"))
                    local perRate = math.floor(rate/3600)
                    temp = getLang("102337",tostring(perRate),"1")
                elseif tonumber(GlobalData:call("shared"):getProperty("cityTileCountry")) == GridType.NEUTRALLY then
                    if tonumber(GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0")) ~=0 then
                        per = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_2") / (GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0") * 60 * 2)
                    end
                    temp = getLang("102337",tostring(per),"1")
                elseif tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_DESPOT 
                        or tonumber(GlobalData:call("shared"):getProperty("serverType")) == ServerType.SERVER_EMPIRE then
                    if self.fireRate then
                        temp = getLang("102337",tostring(self.fireRate),"1")
                    end
                else
                    if GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0") ~= 0 then
                        per = GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire1_0") * 60 * 2 / GlobalData:call("shared"):getProperty("worldConfig"):getProperty("fire_0")
                    end
                    temp = getLang("102337","1",string.format("%.1f",per))
                    local index = WorldController:call("getInstance"):call("getSelfCityIndex")
                    local bossRate = WorldBossController:call("getInstance"):call("getCityFireRate",index)
                    if bossRate > 0 then
                        local perRate = math.floor(bossRate/3600)
                        temp = getLang("102337",tostring(perRate),"1")
                    end
                end
            end
            self.m_statusDesc:setString(temp)
            self.m_timeTxt:setString(getLang("102336"))
            self.m_timeDesc:setString(getLang("102338",timestr))   
        else 
            self.m_defMsgLabel:setString(getLang("102341")) 
            self.m_timeTxt:setString(getLang("102336"))
            self.m_timeDesc:setString(getLang("102344"))
            self.m_statusTxt:setString(getLang("102342"))
            self.m_statusDesc:setString(getLang("102343"))
            self:changeST(0)
        end
    end
    local pro = cityDefFix * 1.0 / cityDefMax
    pro = math.min(pro,1)
    pro = math.max(0, pro)
    self.m_defbar:setScaleX(pro)
    self.m_defbarLabel:setString(getLang("102170", CC_CMDITOA(cityDefFix), CC_CMDITOA(cityDefMax)))

    if self.isDespot and self.isInBattleZone then
        self.m_defBtn:setEnabled(false)
        self.m_fufeiBtn:setEnabled(false)
    end
    --跨服王座战燃烧buff更新
    if self.fireStateEnd and (self.fireStateEnd > 0) and (now > self.fireStateEnd) then
        local crossThroneManager = require("game.crossThrone.CrossThroneManager")
        crossThroneManager:requestDefenseData()

        self.fireStateEnd = 0
    end 
end

function LuaCityDefenseView:onTouchBegan(x, y)
    return true
end

function LuaCityDefenseView:onTouchMoved(x, y)
end

function LuaCityDefenseView:onTouchEnded(x, y)
end

-------------------------------------------- LuaCityDefenseView End --------------------------------------------