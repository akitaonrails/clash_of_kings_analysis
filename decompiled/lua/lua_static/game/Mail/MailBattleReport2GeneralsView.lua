--[[ 
	新战报-领主界面
	2019.10.29	Awen
 ]]
local MailBattleReport2GeneralsView = class("MailBattleReport2GeneralsView", function() return PopupBaseView:create() end)
local MailManager = require("game.Mail.MailManager").getInstance()

function MailBattleReport2GeneralsView.create(data)
    local view = MailBattleReport2GeneralsView.new()
    Drequire("game.Mail.MailBattleReport2GeneralsView_ui"):create(view, 0)
    registerTouchHandler(view)
    view:setTouchEnabled(true)
    view:initView(data)
    return view
end
 
function MailBattleReport2GeneralsView:initView(data)
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    -- 领主
    local _user
    if data.infoDic.side == "attack" then
        _user = MailManager:getMailInfo():getProperty("attUser")
    else
        _user = MailManager:getMailInfo():getProperty("defUser")
    end
    local _name, _head = MailManager:getHeadAndName(dictToLuaTable(_user), 70)
    self.ui.m_labelName:setString(_name)
    self.ui.m_nodePic:removeAllChildren()
    self.ui.m_nodePic:addChild(_head)

    -- 等级
    local level = atoi(data.level)
    if level > 0 then
        self.ui.m_labelLv:setString(getLang("115348", data.level))  --115348=等级:{0}
    end
    
    -- 装备
    for i,v in ipairs(data.equipList or {}) do
        self:setItem(self.ui['m_nodeIcon' .. i], self.ui["m_labelLv" .. i], v, 74)
    end

    -- 龙晶
    if data.dragonCrystal then
        self:setItem(self.ui.m_nodePic7, self.ui.m_labelLv7, data.dragonCrystal, 90)
    end

    -- 神器
    if data.crown and data.crown.crownId then
        local CrownManager = require("game.crown.CrownManager")
        local _iconName =  CrownManager.getCrownSmallPic(data.crown.crownId)
        local _icon = CCLoadSprite:createSprite(_iconName)
        CCCommonUtilsForLua:call('setSpriteMaxSize', _icon, 105)
        self.ui.m_nodeCrownPic:addChild(_icon)

	    local crownManager = require("game.crown.CrownManager")
        self.ui.m_labelCrownName:setString(getLang(crownManager.getCrownNameByClassAndId(data.crown.classLevel, data.crown.crownId)))
    else
        self.ui.m_nodeCrownName:setVisible(false)
    end
end

-- 
function MailBattleReport2GeneralsView:setItem(node, label, data, size)
    node:removeAllChildren()
    if data and data.itemId then
        local _info = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(data.itemId))
        if _info then
            -- 背景颜色图
            local _itemColorName = CCCommonUtilsForLua:call("getToolBgByColor", _info:call("getColor"))
            local _itemColor = CCLoadSprite:createSprite(_itemColorName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _itemColor, size)
            node:addChild(_itemColor)

            -- 图标
            local _itemIconName = CCCommonUtilsForLua:call("getIcon", data.itemId)
            local _itemIcon = CCLoadSprite:createSprite(_itemIconName)
            CCCommonUtilsForLua:call('setSpriteMaxSize', _itemIcon, size)
            node:addChild(_itemIcon)

            -- 等级
            label:setString("Lv." .. _info:call("getLevel"))

            if data.strength_level and atoi(data.strength_level) > 0 then
                local _iconName = string.format("equipment_strength_%s.png", data.strength_level)
                local _icon = CCLoadSprite:createSprite(_iconName)
                _icon:setPosition(cc.p(20, 30))
                node:addChild(_icon)
            end
        end
    end
end

-- 点击关闭
function MailBattleReport2GeneralsView:onClickBtnClose()
    PopupViewController:call("removePopupView", self)
end

function MailBattleReport2GeneralsView:onTouchBegan(x, y)
    if touchInside(self.ui.m_bg, x, y) then
        return false
    end
    return true
end

function MailBattleReport2GeneralsView:onTouchMoved(x, y)
end

function MailBattleReport2GeneralsView:onTouchEnded(x, y)
    self:onClickBtnClose()
end

return MailBattleReport2GeneralsView
