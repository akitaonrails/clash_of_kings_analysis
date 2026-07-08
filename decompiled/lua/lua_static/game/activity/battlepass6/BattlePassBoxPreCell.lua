--[[ 
	试炼宝箱奖励预览单元格
	2019.8.27	Awen
 ]]
local BattlePassBoxPreCell = class("BattlePassBoxPreCell", function () return CCTableViewCell:new() end)

function BattlePassBoxPreCell:create()
	local cell = BattlePassBoxPreCell.new()
    Drequire("game.activity.battlepass6.BattlePassBoxPreCell_ui"):create(cell)
    return cell	
end

function BattlePassBoxPreCell:refreshCell(info, idx)
    if info and info.title then
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeItem:setVisible(false)

        -- 图标
        self.ui.m_nodeTitleIcon:removeAllChildren()
        local _iconName = info.icon..".png"
        local _iconFrame = CCLoadSprite:call("getSF", _iconName)
        if _iconFrame then
            local _iconSpr = CCLoadSprite:createSprite(_iconName)
            if _iconSpr then
                CCCommonUtilsForLua:call("setSpriteMaxSize", _iconSpr, 65, false)
                self.ui.m_nodeTitleIcon:addChild(_iconSpr)
            end
        end

        -- 标题
        self.ui.m_labelTitle:setString(getLang(info.title))
    else
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeItem:setVisible(true)

        -- 图标
        self.ui.m_nodeItemIcon:removeAllChildren()
        LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_nodeItemIcon, 60, nil, nil, nil, true)

        -- 名称
        local _name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", info.value.id, "name")
        if _name == "" then
            _name = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", info.value.id, "name")
        end
        self.ui.m_labelName:setString(getLang(_name))

        -- 概率
        if info.rate then
            self.ui.m_labelCount:setString(info.rate.."%")
        else
            self.ui.m_labelCount:setString("")
        end
    end
end

return BattlePassBoxPreCell