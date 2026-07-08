-- 规则界面
local DragonBattleS10RuleView = class("DragonBattleS10RuleView", Drequire("game.worldCraft.match.RuleView"))

function DragonBattleS10RuleView:ctor(param)
    Drequire("game.worldCraft.match.RuleView_ui"):create(self, 1)
    self.ruleData = {}
    self:initView(param)
end

function DragonBattleS10RuleView:initView(param)
    self.ui.m_nameText:setString(getLang(param.title))
    local xmlData = CCCommonUtilsForLua:getGroupByKey(param.config)

    for id, data in ipairs4ScatteredT(xmlData) do
        table.insert(self.ruleData, data)
    end

    registerTouchHandler(self)
    
    if #self.ruleData > 0 then
        self:createPageNode()
        self:createTableView()
    end
end

return DragonBattleS10RuleView