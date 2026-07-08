local ArmsDrillRewardListCell = class("ArmsDrillRewardListCell", function()
    return cc.Layer:create()
end)

function ArmsDrillRewardListCell:create()
	local view = ArmsDrillRewardListCell.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardListCell_ui"):create(view)
    view:initView()
	return view
end

function ArmsDrillRewardListCell:ctor()
    
end

function ArmsDrillRewardListCell:initView()
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
end

function ArmsDrillRewardListCell:refreshCell(info)
    self.m_info = info
    if info.legion then
        self.ui.m_nodeBox:setVisible(true)
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeItem:setVisible(false)

        self.ui.m_lbBox:setString(getLang(info.legion.title))
    elseif info.titleData then
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeItem:setVisible(false)
        self.ui.m_nodeBox:setVisible(false)

        -- 图标
        self.ui.m_nodeTitleIcon:removeAllChildren()
        local _iconName = info.titleData.icon
        local _iconFrame = CCLoadSprite:call("getSF", _iconName)
        if _iconFrame then
            local _iconSpr = CCLoadSprite:createSprite(_iconName)
            if _iconSpr then
                CCCommonUtilsForLua:call("setSpriteMaxSize", _iconSpr, 65, false)
                self.ui.m_nodeTitleIcon:addChild(_iconSpr)
            end
        end

        -- 标题
        self.ui.m_labelTitle:setString(getLang(info.titleData.title))
    else
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeItem:setVisible(true)
        self.ui.m_nodeBox:setVisible(false)

        self.ui.m_nodeItemIcon:removeAllChildren()
        local itemData = info
        local itemId = info.itemId
        if itemData.itemId then
            itemData = {
                quiz = 1 ,
                itemId = info.itemId,
                type = 0,
                num = info.itemCount
            }
        else
            itemId = info.value.id
        end
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
        item:refreshCell(itemData)
        item:setAnchorPoint(ccp(0.5, 0.5))
        item:setScale(1.1)
        self.ui.m_nodeItemIcon:addChild(item)

        local _name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", itemId, "name")
        if _name == "" then
            _name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", itemId, "name")
        end
        self.ui.m_labelName:setString(getLang(_name))

        if info.setRate then
            self.ui.m_labelCount:setString(info.value.rate.."%")
        end
    end
end

return ArmsDrillRewardListCell