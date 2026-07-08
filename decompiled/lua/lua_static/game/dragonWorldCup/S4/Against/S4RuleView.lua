-- 世界杯S4 规则界面
local S4RuleView = class("S4RuleView", Drequire("game.worldCraft.match.RuleView"))

function S4RuleView:ctor()
    Drequire("game.worldCraft.match.RuleView_ui"):create(self, 1)
    self.ruleData = {}
    self:initView()
end

function S4RuleView:initView()
    self.ui.m_nameText:setString(getLang("52133287"))
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wag_explain")

    for id, data in ipairs4ScatteredT(xmlData) do
        table.insert(self.ruleData, data)
    end

    registerTouchHandler(self)
    
    if #self.ruleData > 0 then
        self:createPageNode()
        self:createTableView()
    end
end

return S4RuleView