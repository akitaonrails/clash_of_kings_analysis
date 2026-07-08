MerchantExchangeView = class("MerchantExchangeView", function()
        return PopupBaseView:create()
    end
)
MerchantExchangeView.__index = MerchantExchangeView


local MSG_MERCHANT_EXCHANGE_GET = "msg.merchant.exchange.get"
local MSG_METCHANT_EXCHANGE_YESNO = "msg.merchant.exchange.yesno"
local SHOW_CUR_WAITE = "show.cur.waite"
local DEL_CUR_WAITE = "del.cur.waite"

local MERCHANT_EXCHANGE_DATAGET = "trade.info"
local MERCHANT_EXCHANGE_OPERATE_YES = "trade.exchange"
local MERCHANT_EXCHANGE_OPERATE_NO = "trade.cancel"
local SHOW_CUR_WAITE = "show.cur.waite"
local DEL_CUR_WAITE = "del.cur.waite"
local TRADE_YES_STATE = "trade.yes.state"
local TRADE_NO_STATE = "trade.no.state"
local TRADE_OK_RESUME = "trade.ok.resume"
-- local MERCHANT_HANDLERECEIVE_GET = "handleRecieve.data.get"
-- local MERCHANT_HANDLERECEIVE_YES = "handleRecieve.operate.yes"
-- local MERCHANT_HANDLERECEIVE_NO = "handleRecieve.operate.no"
--------------------------- 发送请求 Start ---------------------------
--兑换操作NO
local ExchangeOperateNOCommand = class("ExchangeOperateNOCommand", LuaCommandBase)
function ExchangeOperateNOCommand.create()
    local ret = ExchangeOperateNOCommand.new()
    ret:initWithName(MERCHANT_EXCHANGE_OPERATE_NO)
    return ret
end

function ExchangeOperateNOCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MERCHANT_EXCHANGE_OPERATE_NO then
        return false
    end

    MyPrint("ExchangeOperateNOCommand:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("ExchangeOperateNOCommand.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MerchantExchangeController:call("getInstance"):call("endExchangeOperInfoNO",params);
    dump(params,"ExchangeOperateNOCommand:handleReceive: ")
    return true
end

--兑换操作YES
local ExchangeOperateYESCommand = class("ExchangeOperateYESCommand", LuaCommandBase)
function ExchangeOperateYESCommand.create()
    local ret = ExchangeOperateYESCommand.new()
    ret:initWithName(MERCHANT_EXCHANGE_OPERATE_YES)
    return ret
end

function ExchangeOperateYESCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MERCHANT_EXCHANGE_OPERATE_YES then
        return false
    end

    MyPrint("ExchangeOperateYESCommand:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("ExchangeOperateYESCommand.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MerchantExchangeController:call("getInstance"):call("endExchangeOperInfoYES",params);
    dump(params,"ExchangeOperateYESCommand:handleReceive: ")
    return true
end

--获取兑换信息
local MerchantExchangeCommand = class("MerchantExchangeCommand", LuaCommandBase)
function MerchantExchangeCommand.create()
    local ret = MerchantExchangeCommand.new()
    ret:initWithName(MERCHANT_EXCHANGE_DATAGET)
    return ret
end

function MerchantExchangeCommand:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= MERCHANT_EXCHANGE_DATAGET then
        return false
    end

    MyPrint("MerchantExchangeCommand:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        dump("MerchantExchangeCommand.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MerchantExchangeController:call("getInstance"):call("endGetExchangeInfo",params);
    dump(params,"MerchantExchangeCommand:handleReceive: ")
    return true
end
--------------------------- 发送请求 End ---------------------------

------------------------------------------ MerchantExchangeView Start --------------------------------------------

function MerchantExchangeView:create()
    local view = MerchantExchangeView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function MerchantExchangeView:initView()
    if self:init(true, 0) == false then
        MyPrint("MerchantExchangeView init error")
        return false
    end
    self:setHDPanelFlag(true)    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/MerchantexchangeViewLua.ccbi"
    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        ccbiURL = "hdccbi/MerchantexchangeViewLua.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("MerchantExchangeView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    --设置ccb坐标
    if self.m_bIsPad then
        local winsize = cc.Director:getInstance():getIFWinSize()
        self.ccbNode:setPosition(cc.p(winsize.width / 2,winsize.height / 2))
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
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        MyPrint("MerchantExchangeView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self.m_nameL:setString(getLang("113213"));
    self.m_contentL:setString(getLang("113206"));
    CCCommonUtilsForLua:setButtonTitle(self.m_btnleftB, getLang("113209"));
    CCCommonUtilsForLua:setButtonTitle(self.m_btnrightB, getLang("113208"));
    self.m_superValue:setString(getLang("2000756"));
    self.m_superValue:setVisible(false);
    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.m_desNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.m_waitInterface = nil
    return true
end

function MerchantExchangeView:onEnter()
    self:register()
    if MerchantExchangeController:call("getInstance"):getProperty("m_strInfo") == nil or MerchantExchangeController:call("getInstance"):getProperty("m_strInfo") == "" then
        MerchantExchangeController:call("getInstance"):call("startGetExchangeInfo");
    else
        MerchantExchangeController:call("getInstance"):call("praseStrInfo");
        self:exchangeDataShow(nil);
    end
end

function MerchantExchangeView:register()
    local t = tolua.cast(self, "cc.Node")
    local function exchangeDataShow( ref )
        MyPrint("MerchantExchangeView:exchangeDataShow")
        self:exchangeDataShow()
    end    
    local handler1 = t:registerHandler(exchangeDataShow)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, MSG_MERCHANT_EXCHANGE_GET)
    local function exitPopup( ref )
        MyPrint("MerchantExchangeView:exitPopup")
        self:exitPopup()
    end    
    local handler2 = t:registerHandler(exitPopup)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_METCHANT_EXCHANGE_YESNO)
    local function onShowWateInterFace( ref )
        MyPrint("MerchantExchangeView:onShowWateInterFace")
        self:onShowWateInterFace()
    end    
    local handler3 = t:registerHandler(onShowWateInterFace)
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, SHOW_CUR_WAITE)
    local function onDelShowWateInterFace( ref )
        MyPrint("MerchantExchangeView:onDelShowWateInterFace")
        self:onDelShowWateInterFace()
    end    
    local handler4 = t:registerHandler(onDelShowWateInterFace)
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, DEL_CUR_WAITE) 
end
function MerchantExchangeView:onExit()
    self:onDelShowWateInterFace();
    CCSafeNotificationCenter:call("postNotification", TRADE_OK_RESUME)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_MERCHANT_EXCHANGE_GET)
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_METCHANT_EXCHANGE_YESNO)
    CCSafeNotificationCenter:unregisterScriptObserver(self, SHOW_CUR_WAITE)
    CCSafeNotificationCenter:unregisterScriptObserver(self, DEL_CUR_WAITE)
end

function MerchantExchangeView:onTouchBegan(x, y)
    if not isTouchInside(self.m_bgN, x,y) then
        return true
    end
    if isTouchInside(self.m_bg1, x,y) then
        self:setRewardDesc(0)
        return true;
    end
    if isTouchInside(self.m_bg2, x,y) then
        self:setRewardDesc(1)
        return true;
    end
    return false;
end

function MerchantExchangeView:onTouchMoved(x, y)
end

function MerchantExchangeView:onTouchEnded(x, y)
    if self.m_desNode:isVisible() then
        self.m_desNode:setVisible(false);
    end
    if not isTouchInside(self.m_bgN, x,y) then
        PopupViewController:call("removePopupView",self) 
    end
end

function MerchantExchangeView:onClickButtonYes()
    --想后台推送数据，表明要书数据处理 type = 2    
    local function confirmFunc()
        self:onCloseConfirm()
    end
    if MerchantExchangeController:call("getInstance"):call("isToolCanExchange") then
        MyPrint("isToolCanExchange")
        CCSafeNotificationCenter:call("postNotification", TRADE_NO_STATE)
        MerchantExchangeController:call("getInstance"):call("startExchangeOperInfoYES");
    else
        local dialog = YesNoDialog:show(getLang("113214"),confirmFunc)
        dialog:call("setCloseCallback",confirmFunc)
    end
end

function MerchantExchangeView:onClickButtonNo()
    local function confirmFuncNo()
        self:onsuretoleave()
    end
    local function confirmFuncClose()
        self:onjustclose()
    end
    local dialog = YesNoDialog:show(getLang("113210"), confirmFuncNo,0,true,confirmFuncClose)
    dialog:call("showCancelButton");
    dialog:call("setYesButtonTitle", getLang("113211"))
    dialog:call("setNoButtonTitle", getLang("113212"))
    dialog:call("setCloseOnNoButton",true)
end  

function MerchantExchangeView:exchangeDataShow(p)
    self.oriItem = MerchantExchangeController:call("getInstance"):getProperty("m_haveToolId");
    self.excItem = MerchantExchangeController:call("getInstance"):getProperty("m_exchangeId");
    local oriItemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.oriItem))
    local oriPic = CCLoadSprite:createSprite(oriItemInfo:getProperty("icon")..".png")
    local excItemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.excItem))
    local excPic = CCLoadSprite:createSprite(excItemInfo:getProperty("icon")..".png")
    local colorPath = CCCommonUtilsForLua:call("getToolBgByColor",oriItemInfo:getProperty("color"));
    local colorSpr = CCLoadSprite:createSprite(tostring(colorPath));
    CCCommonUtilsForLua:setSpriteMaxSize(colorSpr,95);
    self.m_leftN:addChild(colorSpr);
    colorPath = CCCommonUtilsForLua:call("getToolBgByColor",excItemInfo:getProperty("color"));
    local colorrightSpr = CCLoadSprite:createSprite(tostring(colorPath));
    CCCommonUtilsForLua:setSpriteMaxSize(colorrightSpr,95);
    self.m_rightN:addChild(colorrightSpr);
    self.m_leftN:addChild(oriPic);
    self.m_rightN:addChild(excPic);
    if oriItemInfo:getProperty("type") == 3 and oriItemInfo:call("getPara") ~= "" then
        local numBG = CCLoadSprite:call("createScale9Sprite","BG_quatnity.png");
        numBG:setColor(CCCommonUtilsForLua:call("getItemColor",oriItemInfo:getProperty("color")));
        numBG:setOpacity(200);
        numBG:setPreferredSize(cc.size(95, 95*0.3));
        local numIF = cc.LabelBMFont:create(CC_ITOA_K(tonumber(oriItemInfo:call("getPara"))), "pve_fnt_boss.fnt")
        numIF:setScale(0.35);
        self.m_leftN:addChild(numBG);
        self.m_leftN:addChild(numIF);
    end
    if excItemInfo:getProperty("type") == 3 and excItemInfo:call("getPara") ~= "" then
        local numBG = CCLoadSprite:call("createScale9Sprite","BG_quatnity.png");
        numBG:setColor(CCCommonUtilsForLua:call("getItemColor",excItemInfo:getProperty("color")));
        numBG:setOpacity(200);
        numBG:setPreferredSize(cc.size(95, 95*0.3));
        local numIF = cc.LabelBMFont:create(CC_ITOA_K(tonumber(excItemInfo:call("getPara"))), "pve_fnt_boss.fnt")
        numIF:setScale(0.35);
        self.m_rightN:addChild(numBG);
        self.m_rightN:addChild(numIF);
    end
    self.m_leftlabelL:setString(tostring(MerchantExchangeController:call("getInstance"):getProperty("m_haveToolNum")));
    self.m_rightlabelL:setString(tostring(MerchantExchangeController:call("getInstance"):getProperty("m_exchangeNum")));
    MyPrint("self.oriItem ",MerchantExchangeController:call("getInstance"):getProperty("m_haveToolNum"))
    MyPrint("self.excItem ",MerchantExchangeController:call("getInstance"):getProperty("m_exchangeNum"))
    self.m_lefthaveL:setString(getLang("113207", tostring(oriItemInfo:call("getCNT"))));
    if tonumber(oriItemInfo:call("getCNT")) < tonumber(MerchantExchangeController:call("getInstance"):getProperty("m_haveToolNum")) then
        self.m_lefthaveL:setColor(cc.c3b(200, 0, 0));
    end
    --超值展示
    if tonumber(MerchantExchangeController:call("getInstance"):getProperty("m_superValue")) == 1 then
        self.m_superValue:setVisible(true);
        local node = cc.Node:create();
        for i=0,2 do
            local particle = ParticleController:call("createParticle", "BusinessIcon_"..i)
            particle:setPosition(cc.p(0, 0));
            node:addChild(particle);
        end   
        node:setScale(1.3);
        self.m_particleNode:removeAllChildren();
        self.m_particleNode:addChild(node);
        local particle = ParticleController:call("createParticle", "BusinessIcon_3");
        particle:setPosition(cc.p(0, 0));
        particle:setScale(1.3);
        self.m_rightN:addChild(particle);
    end
end

function MerchantExchangeView:exitPopup(  )
    PopupViewController:call("removePopupView",self);
end

function MerchantExchangeView:onShowWateInterFace()

    self.m_waitInterface = GameController:call("showWaitInterface1", self.m_bgN)
end

function MerchantExchangeView:onDelShowWateInterFace()
    if self.m_waitInterface then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil;
    end
end

function MerchantExchangeView:setRewardDesc(index)
    self.descNode:setVisible(true)
    if index == 0 then
        local oriItemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.oriItem))
        self.m_desNode:setVisible(true)
        self.descNode:call("setItemNameAndContent", oriItemInfo:call("getName"), getLang(oriItemInfo:getProperty("des")))
    elseif index == 1 then
        local excItemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(self.excItem))
        self.m_desNode:setVisible(true)
        self.descNode:call("setItemNameAndContent", excItemInfo:call("getName"), getLang(excItemInfo:getProperty("des")))
    end
end

function MerchantExchangeView:onjustclose()
    PopupViewController:call("removePopupView",self) 
end

function MerchantExchangeView:onsuretoleave()
    --向后台传递数据，表明要更新数据 type = 1
    CCSafeNotificationCenter:call("postNotification", TRADE_NO_STATE)
    MerchantExchangeController:call("getInstance"):call("startExchangeOperInfoNO");
    PopupViewController:call("removePopupView",self) 
end

function MerchantExchangeView:onCloseConfirm()
    --向后台传递数据，表明要更新数据 type = 1
    PopupViewController:call("removePopupView",self) 
end


return MerchantExchangeView







