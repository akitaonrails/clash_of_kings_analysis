--@author: mm
--@date: 2016-11-24

--pre decl
local print = print
local math = math
local loprint = function(...)
    -- print(...)
end
local WorldResourceType = WorldResourceType
local CC_SECTOA = format_time
local CC_ITOA = tostring
local isTouchInside = isTouchInside
local CC_CMDITOA = CC_CMDITOA 
local CCCommonUtilsForLua = CCCommonUtilsForLua
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
--local tc = ToolController:call("getInstance")
--local ec = EquipmentController:call("getInstance")
local CCLoadSprite = CCLoadSprite
local GameController = GameController
local ccud = cc.UserDefault:getInstance()

require("game.longjing.EquipLongjingVars") --EquipLongjingVars

--const
local MSG_BUY_LONGJING = "msg.buy.longjing"
local EQUIP_PUTON_MSG = "equip.puton.msg"
local EQUIP_TAKEOFF_MSG = "equip.takeoff.msg"
local MSG_BUY_CONFIRM_OK = "buy.confirm.ok"

--class
local EquipLongjingCell = class("EquipLongjingCell",
    function()
        return cc.LayerColor:create() --cc.c4b(255,0,0,255)
    end
)

--fields
EquipLongjingCell.m_touchNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_particleNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_lineNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_subLineNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_openLNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_openSubLNode = nil --CCSafeObject<CCNode>

EquipLongjingCell.m_parNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_picNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_nameLabel = nil --CCSafeObject<CCLabelIF>
EquipLongjingCell.m_putMarkNode = nil --CCSafeObject<CCNode>
EquipLongjingCell.m_newTipSpr = nil --CCSafeObject<CCLabelIF>

EquipLongjingCell.m_itemId = 0 --int
EquipLongjingCell.m_equipId = 0 --int
EquipLongjingCell.m_lockEquipId = 0 --int
EquipLongjingCell.m_idx = 0 --int
EquipLongjingCell.m_state = 0 --int
EquipLongjingCell.m_equipUUid = "" --string
EquipLongjingCell.m_isClick = false --bool
local lightParPositionYs = {75,40,0,0,0}
local darkParPositionYs = {75,40,0,0,0}
--functions
function EquipLongjingCell:create(itemIds, idx) -- EquipLongjingCell*-int/int(注意，这个值和你理解的不一样)
    local ret = EquipLongjingCell.new()
    if ret and ret:initView(itemIds, idx) then
        return ret
    end
    return nil
end

function EquipLongjingCell:initView(itemIds, idx) --bool-int/int

    local ret = true

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "EquipLongjingCell_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("EquipLongjingCell loadccb error")
        return false
    else
        -- loprint("EquipLongjingCell loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self.parNodes = {self.m_ParNode1,self.m_ParNode2,self.m_ParNode3,self.m_ParNode4,self.m_ParNode5}
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:setData(itemIds, idx)

    return ret
end

function EquipLongjingCell:setData(itemId, idx)
    self.m_itemId = itemId;
    self.m_idx = idx;
    self.m_isClick = false;
    
    if (idx%2==1) then
        self.m_subLineNode:setVisible(false)
        self.m_openSubLNode:setVisible(false)
        self.m_lineNode:setRotation(90)
        self.m_openLNode:setRotation(90)
    else 
        self.m_subLineNode:setVisible(true)
        self.m_openSubLNode:setVisible(true)
        if (idx == 0) then
            self.m_lineNode:setRotation(90)
            self.m_openLNode:setRotation(90)
            self.m_subLineNode:setRotation(90)
            self.m_openSubLNode:setRotation(90)
        elseif (idx%4==0) then
            self.m_lineNode:setRotation(180)
            self.m_openLNode:setRotation(180)
        end
    end

    local tc = ToolController:call("getInstance")
    local toolInfo = tc:call("getToolInfoByIdForLua", self.m_itemId) --ToolInfo&
    local equipId = tonumber(toolInfo:getProperty("equipId"))
    self.m_equipId = equipId
    
    self:makeDataState()
    
    if (EquipLongjingVars.dataSize-1 == self.m_idx) then
        self.m_lineNode:setVisible(false)
        self.m_openLNode:setVisible(false)
    end
end

function EquipLongjingCell:makeDataState()
    self.m_equipUUid = ""
    self.m_state = 0
    self.m_openLNode:setVisible(true)
    self.m_picNode:removeAllChildren()
    self.m_parNode:removeAllChildren()
    self.m_nameLabel:setString("")
    self.m_newTipSpr:setVisible(false)
    
-- //    auto& info = EquipmentController:getInstance()->EquipmentInfoMap[self.m_equipId];

    local ec = EquipmentController:call("getInstance")
    local info = ec:call("getEquipInfoById", self.m_equipId) --EquipmentInfo
    if not info then
        return
    end
    
    self.m_lockEquipId = info:call("getPrv_level")
    self.m_nameLabel:setString( _lang(info:call("getName")) )
    local picStr = CCCommonUtilsForLua:call("getIcon", CC_ITOA(self.m_itemId)) --string
    local icon = CCLoadSprite:call("createSprite", picStr, CCLoadSpriteType_EQUIP)
    
    local info_color = info:call("getColor") --int
    local bgName = "";
    bgName = bgName .. "color_c_" .. CC_ITOA(info_color) .. ".png"
    local iconBg = CCLoadSprite:call("createSprite", bgName)
    
    self.m_equipUUid = ec:call("IsHaveEquipById", self.m_equipId)
    if ( self.m_equipUUid ~= "" ) then--有该龙晶

        
        if (EquipLongjingVars.dataSize-1 == self.m_idx) then
            self.m_openLNode:setVisible(false)
        end
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90, true)
        self.m_picNode:addChild(iconBg)
        self.m_picNode:addChild(icon)

        
        local curOnEquip = 0
        local tmpEquip = ec:call("FindOnEquipBySite",6) --string
        if (tmpEquip ~= "") then
            local minfo = ec:call("getMyEquipInfoByUuid",tmpEquip) --MyEquipmentInfo
            if minfo and minfo:call("getBeOn") then
                curOnEquip = minfo:call("getEquipId")
            end
        end
        if (self.m_equipId == curOnEquip) then
            self.m_putMarkNode:setVisible(true)
            self.m_state = 0
        else 
            self.m_putMarkNode:setVisible(false)
            self.m_state = 1
        end
        
        local isNew = ccud:getIntegerForKey(CC_ITOA(self.m_equipId), 0)
        if (isNew==1) then
            self.m_newTipSpr:setVisible(true)
        end
        local initateType = ec:call("getMyEquipInfoByUuid",self.m_equipUUid):call("getinitateType")
        self:showInitatePar(initateType)
    else
        self.m_openLNode:setVisible(false)
        self.m_putMarkNode:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", icon, true)
        CCCommonUtilsForLua:call("setSpriteGray",iconBg, true)
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 90, true)

        self.m_picNode:addChild(iconBg)
        self.m_picNode:addChild(icon)

        local tmpEquipUUid = ec:call("IsHaveEquipById", self.m_lockEquipId) --string
        if ( self.m_lockEquipId==0  or tmpEquipUUid ~= "") then --有前置龙晶，可以购买该龙晶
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
            self.m_parNode:addChild(particle)
        else --不能购买
            self.m_state = 3
        end
    end
    
end

function EquipLongjingCell:onEnter()
    -- CCNode:onEnter();

    local t = tolua.cast(self, "cc.Node")

    local onRetBuyToolCb = function (obj) self:onRetBuyTool(obj) end
    local handler = t:registerHandler(onRetBuyToolCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, MSG_BUY_LONGJING)

    local setPutOnCb = function (obj) self:setPutOn(obj) end
    local handler = t:registerHandler(setPutOnCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, EQUIP_PUTON_MSG)

    local setPutOnCb = function (obj) self:setPutOn(obj) end
    local handler = t:registerHandler(setPutOnCb)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, EQUIP_TAKEOFF_MSG)
end

function EquipLongjingCell:onExit() 
    CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_BUY_LONGJING)
    CCSafeNotificationCenter:unregisterScriptObserver(self, EQUIP_PUTON_MSG)
    CCSafeNotificationCenter:unregisterScriptObserver(self, EQUIP_TAKEOFF_MSG)
    -- CCNode:onExit();
end

function EquipLongjingCell:cellTouchEnded(x, y) --bool-int/int

    local tc = ToolController:call("getInstance")
    if isTouchInside(self.m_touchNode, x, y) then
        -- CCLOG("state %d",self.m_state);
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

        if (self.m_state==0 or self.m_state==1) then
            if (self.m_newTipSpr:isVisible()) then
                self.m_newTipSpr:setVisible(false)
                ccud:setIntegerForKey(CC_ITOA(self.m_equipId), 0)
                ccud:flush()
            end
            --反调equipinfoview
            if CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") then
                local view = Drequire("game.longjing.LongjingInfoView"):create(self.m_equipUUid)
                PopupViewController:addPopupView(view)
            else
                -- local view = Drequire("game.longjing.LongjingInfoView"):create(self.m_equipUUid)
                -- PopupViewController:addPopupView(view)
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("EquipInfoView"), "name")
                dict:setObject(CCString:create(self.m_equipUUid), "equipUUid")
                LuaController:call("openPopViewInLua", dict)
            end
            -- PopupViewController:getInstance()->addPopupView(EquipInfoView:create(self.m_equipUUid));
        else 
            if(self.m_isClick) then
                return true
            end
            self.m_isClick = true
            
            local info = tc:call("getToolInfoByIdForLua", self.m_itemId) --ToolInfo&
            local price = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_itemId), "price_crystal")) -- info:getProperty("LongJing_price") --float/double problem
            local info_name = info:call("getName")
            local info_limitLv = info:getProperty("limitLv")
            local info_itemId = info:getProperty("itemId")
            local info_des = info:getProperty("des")
            local info_color = info:getProperty("color")
            local info_equipId = info:getProperty("equipId")
            local cCount = 1
            local name = info_name .. "   " .. _lang("102203") .. " " .. CC_ITOA(info_limitLv)
            --开启龙晶购买界面
            local dialogYesFunc = function()
                self:onBuyTool(nil)
            end

            local LongJingBuyView = Drequire("game.longjing.LongJingBuyView")
            local dialog = LongJingBuyView:show(CCCommonUtilsForLua:call("getIcon", CC_ITOA(info_itemId)), name, info_des, price, info_color, dialogYesFunc, self.m_picNode:convertToWorldSpace(cc.p(0,0)), WorldResourceType.LongJing, cCount)
            if dialog then
                dialog:setCloseCallback(function() self:onCloseConfirm() end)
                dialog:setLimitMsg(tonumber(info_equipId))
            end
        end
        return true
    end
    return false
end

function EquipLongjingCell:onBuyTool(ccObj)
    local buyCount = 1
    local tc = ToolController:call("getInstance")
    local info1 = tc:call("getToolInfoByIdForLua", self.m_itemId)
    tc:call("buyLongJingEquip", self.m_itemId, buyCount, nil, 0, false, true, "")
    --AdjustII:BuyDragonShard
    local param = {itemId = self.m_itemId, amount = buyCount}
    -- sendAdjustStatistic("BuyDragonShard", param)
end

function EquipLongjingCell:onCloseConfirm()
    self.m_isClick=false
end

function EquipLongjingCell:setPutOn(obj)
    -- CCString* equipItemId = dynamic_cast<CCString*>(obj);
    local equipItemId = obj
    if equipItemId then
        local uuid = equipItemId:getCString()
        if (uuid == self.m_equipUUid) then
            self:makeDataState()
        else 
            if self.m_putMarkNode:isVisible() then
                self:makeDataState()
            end
        end
    end
end

function EquipLongjingCell:onRetBuyTool(obj)
    local ec = EquipmentController:call("getInstance")
    -- CCString* equipItemId = dynamic_cast<CCString*>(obj);
    local equipItemId = obj
    if equipItemId then
        local retEquipId = equipItemId:intValue()
        if (retEquipId == self.m_equipId or retEquipId == self.m_lockEquipId) then
            self.m_isClick = false
            self:makeDataState()
            if (retEquipId == self.m_equipId) then

                EquipLongjingVars.CurEquipUUid = ec:call("IsHaveEquipById",self.m_equipId)
                CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK)
                
                ccud:setIntegerForKey(CC_ITOA(self.m_equipId), 1)
                ccud:flush()
                self.m_newTipSpr:setVisible(true)
            end
        end
    end
end


function EquipLongjingCell:showInitatePar( initateType )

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

return EquipLongjingCell