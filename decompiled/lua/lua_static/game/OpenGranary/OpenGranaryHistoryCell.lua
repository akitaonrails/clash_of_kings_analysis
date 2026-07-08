--[[
    OpenGranaryHistoryCell
    开仓放粮-历史记录Cell
]]

local OpenGranaryHistoryCell = class("OpenGranaryHistoryCell", cc.Layer)

function OpenGranaryHistoryCell:create()
    local view = OpenGranaryHistoryCell.new()
    Drequire("game.OpenGranary.OpenGranaryHistoryCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function OpenGranaryHistoryCell:ctor()

end

function OpenGranaryHistoryCell:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    self.ui.m_extraNode:setVisible(false)
    return true
end

function OpenGranaryHistoryCell:refreshCell(cellInfo , idx)
    self.m_cellInfo = cellInfo

    if not self.m_cellInfo then
        return
    end

    local collector = self.m_cellInfo.collector
    if collector.abbr ~= "" then
        self.ui.m_nameLabel:setString(string.join("", "[", collector.abbr, "]", collector.name))
    else  -- 无联盟状态时，[]删除
        self.ui.m_nameLabel:setString(collector.name)
    end
    if collector.abbr ~= self.m_cellInfo.owner.abbr then
        self.ui.m_nameLabel:setColor(cc.c3b(255,0,0))
    else
        self.ui.m_nameLabel:setColor(cc.c3b(255,255,255))
    end
    local rate = self.m_cellInfo.rate * 100
    self.ui.m_detailLabel:setString(getLang("571508", rate)) -- 571508=前往粮仓获得了{0}%的资源

    -- 资源显示顺序
    local type_order = {
        WorldResourceType.Food,
        WorldResourceType.Wood,
        WorldResourceType.Iron,
        WorldResourceType.Stone,
    }

    for index, value in ipairs(type_order) do
        local resInfo = self.m_cellInfo.resources[value]
        self.ui["m_resIcon_"..tostring(index)]:setSpriteFrame(CCLoadSprite:call("loadResource", CCCommonUtilsForLua:call("getResourceIconByType", value)))
        self.ui["m_resLabel_"..tostring(index)]:setString(CCCommonUtilsForLua:call("getResourceNameByType", value))
        self.ui["m_curLabel_"..tostring(index)]:setString(resInfo)
        local size = self.ui["m_resIcon_"..tostring(index)]:getContentSize()
        self.ui["m_resIcon_"..tostring(index)]:setScale(50/size.width)
    end

    if self.m_cellInfo.ext_reward and self.m_cellInfo.ext_reward ~= "" then
        self.ui.m_extraNode:setVisible(true)
        local name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", "36003823", "name")
        local icon = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", "36003823", "icon")
        self.ui["m_resIcon_5"]:setSpriteFrame(CCLoadSprite:call("loadResource", icon..".png"))
        self.ui["m_resLabel_5"]:setString(getLang(name))
        self.ui["m_curLabel_5"]:setString(self.m_cellInfo.ext_reward_count)
        local size = self.ui["m_resIcon_5"]:getContentSize()
        self.ui["m_resIcon_5"]:setScale(50/size.width)
    else
        self.ui.m_extraNode:setVisible(false)
    end
end

function OpenGranaryHistoryCell:onEnter()

end

function OpenGranaryHistoryCell:onExit()

end

return OpenGranaryHistoryCell
