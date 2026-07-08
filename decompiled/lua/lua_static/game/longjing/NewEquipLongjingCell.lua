--@Description: 新版龙晶Cell
--@Author: HanXiaoQiang
--@Date: 2019-06-24 13:59:16
--@LastEditTime: 2019-06-24 13:59:31

local ccud = cc.UserDefault:getInstance()
require("game.longjing.EquipLongjingVars") --EquipLongjingVars

local MSG_BUY_LONGJING = "msg.buy.longjing"
local EQUIP_PUTON_MSG = "equip.puton.msg"
local EQUIP_TAKEOFF_MSG = "equip.takeoff.msg"
local MSG_BUY_CONFIRM_OK = "buy.confirm.ok"

local NewEquipLongjingCell = class("NewEquipLongjingCell",
    function()
        return cc.LayerColor:create() --cc.c4b(255,0,0,255)
    end
)

local lightParPositionYs = {75,40,0,0,0}
local darkParPositionYs = {75,40,0,0,0}

function NewEquipLongjingCell:create(params)
    local ret = NewEquipLongjingCell.new()
    Drequire("game.longjing.NewEquipLongjingCell_ui"):create(ret)
    if ret and ret:initView(params) then
        return ret
    end
    return nil
end

function NewEquipLongjingCell:initView(params) --bool-int/int
    if nil == params or nil == params.itemId then
        return false
    end
    self.parNodes = {self.ui.m_ParNode1,self.ui.m_ParNode2,self.ui.m_ParNode3,self.ui.m_ParNode4,self.ui.m_ParNode5}
    self.m_itemId = params.itemId
    self.m_equipId = params.equipId
    self.condition = params.condition
    self.position = params.position
    self.preLimit = false --前置是否已解锁
    self:setData()    
    return true
end

function NewEquipLongjingCell:setData()  
    self.m_isClick = false
    self:checkCondition()
    self:makeDataState()
end

function NewEquipLongjingCell:checkCondition()
    self.preLimit = true
    if nil == self.condition or #self.condition == 0 then        
        return
    end
    for k,v in pairs(self.condition) do
        local tmpEquipUUid = EquipmentController:call("getInstance"):call("IsHaveEquipById", tonumber(v))
        if tmpEquipUUid == "" then
            self.preLimit = false
            break
        end
    end
end

function NewEquipLongjingCell:makeDataState()
    self.m_equipUUid = ""
    self.m_state = 0
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_parNode:removeAllChildren()
    self.ui.m_nameLabel:setString("")
    self.ui.m_newTipSpr:setVisible(false)

    local ec = EquipmentController:call("getInstance")
    local info = ec:call("getEquipInfoById", self.m_equipId) --EquipmentInfo
    if not info then
        return
    end
    
    self.ui.m_nameLabel:setString( getLang(info:call("getName")) )
    local picStr = CCCommonUtilsForLua:call("getIcon", CC_ITOA(self.m_itemId))
    local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType_EQUIP)
    
    local info_color = info:call("getColor")
    local bgName = "";
    bgName = bgName .. "color_c_" .. CC_ITOA(info_color) .. ".png"
    local iconBg = CCLoadSprite:call("createSprite", bgName)
    
    self.m_equipUUid = ec:call("IsHaveEquipById", self.m_equipId)
    if ( self.m_equipUUid ~= "" ) then--有该龙晶
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90, true)
        self.ui.m_picNode:addChild(iconBg)
        self.ui.m_picNode:addChild(icon)  
        local curOnEquip = 0
        local tmpEquip = ec:call("FindOnEquipBySite",6) --string
        if (tmpEquip ~= "") then
            local minfo = ec:call("getMyEquipInfoByUuid",tmpEquip) --MyEquipmentInfo
            if minfo and minfo:call("getBeOn") then
                curOnEquip = minfo:call("getEquipId")
            end
        end
        if (self.m_equipId == curOnEquip) then
            self.ui.m_putMarkNode:setVisible(true)
            self.m_state = 0
        else 
            self.ui.m_putMarkNode:setVisible(false)
            self.m_state = 1
        end
        
        local isNew = ccud:getIntegerForKey(CC_ITOA(self.m_equipId), 0)
        if (isNew==1) then
            self.ui.m_newTipSpr:setVisible(true)
        end
        local initateType = ec:call("getMyEquipInfoByUuid",self.m_equipUUid):call("getinitateType")
        self:showInitatePar(initateType)
    else
        self.ui.m_putMarkNode:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", icon, true)
        CCCommonUtilsForLua:call("setSpriteGray",iconBg, true)
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90, true)
        self.ui.m_picNode:addChild(iconBg)
        self.ui.m_picNode:addChild(icon)
       
        if self.preLimit then --有前置龙晶，可以购买该龙晶
            self.m_state = 2
            local particle = ParticleController:call("createParticle", "researching")
            if (info_color == 1) then
                particle:setStartColor(cc.c4f(0, 1, 0, 1))
            elseif (info_color == 2) then
                particle:setStartColor(cc.c4f(0, 0.5, 1, 1))
            elseif (info_color == 3) then
                particle:setStartColor(cc.c4f(1, 0, 1, 1))
            elseif (info_color == 4) then
                particle:setStartColor(cc.c4f(1, 0.4, 0, 1))
            elseif (info_color == 5) then
                particle:setStartColor(cc.c4f(1, 1, 0, 1))
            end
            particle:setContentSize(cc.size(1000, 1000))
            particle:setScale(0.75)
            self.ui.m_parNode:addChild(particle)
        else --不能购买
            self.m_state = 3
        end
    end
    
end

function NewEquipLongjingCell:onEnter()
    -- CCNode:onEnter();

    local t = tolua.cast(self, "cc.Node")

    local onRetBuyToolCb = function (obj) self:onRetBuyTool(obj) end
    local handler = t:registerHandler(onRetBuyToolCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUY_LONGJING)

    local setPutOnCb = function (obj) 
        if self and not tolua.isnull(self) then
            self:setPutOn(obj) 
        end
    end
    local handler = t:registerHandler(setPutOnCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, EQUIP_PUTON_MSG)

    local setPutOnCb = function (obj) 
        if self and not tolua.isnull(self) then
            self:setPutOn(obj) 
        end
    end
    local handler = t:registerHandler(setPutOnCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, EQUIP_TAKEOFF_MSG)
end

function NewEquipLongjingCell:onExit() 
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_LONGJING)
    CCSafeNotificationCenter:unregisterScriptObserver(self, EQUIP_PUTON_MSG)
    CCSafeNotificationCenter:unregisterScriptObserver(self, EQUIP_TAKEOFF_MSG)
    -- CCNode:onExit();
end

function NewEquipLongjingCell:cellTouchEnded(x, y)
    local tc = ToolController:call("getInstance")
    if isTouchInside(self.ui.m_touchNode, x, y) then       
        if (self.m_state==0 or self.m_state==1) then
            if (self.ui.m_newTipSpr:isVisible()) then
                self.ui.m_newTipSpr:setVisible(false)
                ccud:setIntegerForKey(CC_ITOA(self.m_equipId), 0)
                ccud:flush()
            end
            local longjing2023 = EquipmentController:call("getInstance"):call("isLongjing2023ByUuid", self.m_equipUUid)    
            if CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") or longjing2023 then
                local view = Drequire("game.longjing.LongjingInfoView"):create(self.m_equipUUid)
                PopupViewController:addPopupView(view)
            else
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("EquipInfoView"), "name")
                dict:setObject(CCString:create(self.m_equipUUid), "equipUUid")
                LuaController:call("openPopViewInLua", dict)
            end
        else 
            if(self.m_isClick) then
                return true
            end
            self.m_isClick = true
            
            local info = tc:call("getToolInfoByIdForLua", self.m_itemId) --ToolInfo&
            local price = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "price_crystal")) -- info:getProperty("LongJing_price") --float/double problem
            local priceType = WorldResourceType.LongJing
            local info_name = info:call("getName")
            local info_limitLv = info:getProperty("limitLv")
            local info_itemId = info:getProperty("itemId")
            local info_des = info:getProperty("des")
            local info_color = info:getProperty("color")
            local info_equipId = info:getProperty("equipId")
            local cCount = 1
            local name = info_name .. "   " .. getLang("102203") .. " " .. CC_ITOA(info_limitLv)
            -- 新龙晶不显示等级
            if EquipmentController:call("getInstance"):call("isLongjing2023ById", tonumber(info_equipId)) then 
                name = info_name
                priceType = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "activate_item")) 
            end
            --开启龙晶购买界面
            local dialogYesFunc = function()
                self:onBuyTool(nil)
            end

            local LongJingBuyView = Drequire("game.longjing.LongJingBuyView")
            local dialog = LongJingBuyView:show(CCCommonUtilsForLua:call("getIcon", CC_ITOA(info_itemId)), name, info_des, price, info_color, dialogYesFunc, self.ui.m_picNode:convertToWorldSpace(cc.p(0,0)), priceType, cCount)
            if dialog then
                dialog:setCloseCallback(function() self:onCloseConfirm() end)
                dialog:setLimitMsg(tonumber(info_equipId))
            end
        end
        return true
    end
    return false
end

function NewEquipLongjingCell:onBuyTool(ccObj)
    local buyCount = 1
    local tc = ToolController:call("getInstance")
    local info1 = tc:call("getToolInfoByIdForLua", self.m_itemId)
    tc:call("buyLongJingEquip", self.m_itemId, buyCount, nil, 0, false, true, "")
    local param = {itemId = self.m_itemId, amount = buyCount}
    -- sendAdjustStatistic("BuyDragonShard", param)
end

function NewEquipLongjingCell:onCloseConfirm()
    self.m_isClick=false
end

function NewEquipLongjingCell:setPutOn(obj)
    local equipItemId = obj
    if equipItemId then
        local uuid = equipItemId:getCString()
        if (uuid == self.m_equipUUid) then
            self:makeDataState()
        else 
            if self.ui.m_putMarkNode:isVisible() then
                self:makeDataState()
            end
        end
    end
end

function NewEquipLongjingCell:onRetBuyTool(obj)
    local ec = EquipmentController:call("getInstance")
    local equipItemId = obj
    if equipItemId then
        local retEquipId = equipItemId:intValue()
        local checkPreId = false
        for k,v in pairs(self.condition) do
            if retEquipId == tonumber(v) then
                checkPreId = true
                break
            end
        end
        if (retEquipId == self.m_equipId or checkPreId) then
            self.m_isClick = false
            self:checkCondition()
            self:makeDataState()
            if (retEquipId == self.m_equipId) then
                EquipLongjingVars.CurEquipUUid = ec:call("IsHaveEquipById",self.m_equipId)
                CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK)
                
                ccud:setIntegerForKey(CC_ITOA(self.m_equipId), 1)
                ccud:flush()
                self.ui.m_newTipSpr:setVisible(true)
            end
        end
    end
end


function NewEquipLongjingCell:showInitatePar( initateType )

    if initateType == 1 then 
        for i=1, 5 do
            self.parNodes[i]:removeAllChildren()
            self.parNodes[i]:setPositionY(lightParPositionYs[i])
            local resName = "longjing_" .. tostring(i) .. "l"
            local particle = ParticleController:call("createParticle", resName)
            particle:setContentSize(cc.size(1000, 1000))
            particle:setScale(0.9)
            self.parNodes[i]:addChild(particle)
        end
        
    elseif initateType == 2 then 
        for i=1, 5 do
            self.parNodes[i]:removeAllChildren()
            self.parNodes[i]:setPositionY(darkParPositionYs[i])
            local resName = "longjing_" .. tostring(i) .. "r"
            local particle = ParticleController:call("createParticle", resName)
            particle:setContentSize(cc.size(1000, 1000))
            particle:setScale(0.9)
            self.parNodes[i]:addChild(particle)
        end
    end
end

return NewEquipLongjingCell