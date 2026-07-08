--[[
    WorldCraftQuizNode
    竞猜界面
]]

local WorldCraftQuizNode = class("WorldCraftQuizNode", cc.Layer)

function WorldCraftQuizNode:create(size)
    local node = WorldCraftQuizNode.new()
    Drequire("game.worldCraft.match.WorldCraftQuizNode_ui"):create(node, 0, size)
    if node:initNode() then return node end
end

function WorldCraftQuizNode:ctor()
    self.quizCtrl = require("game.worldCraft.match.WorldCraftQuizController").getInstance()
end

function WorldCraftQuizNode:initNode()
    self:onClickCurQuiz()
    return true
end

function WorldCraftQuizNode:onEnter()
    registerScriptObserver(self, self.updateInfoView,   "QuizInfoView:updateInfoView")
    registerScriptObserver(self, self.updateHistoryView, "QuizInfoView:updateHistoryView")
end

function WorldCraftQuizNode:onExit()
    unregisterScriptObserver(self, "QuizInfoView:updateInfoView")
    unregisterScriptObserver(self, "QuizInfoView:updateHistoryView")
end

function WorldCraftQuizNode:updateInfoView(paramsDict)
    local data = dictToLuaTable(paramsDict)
    self.ui:setTableViewDataSource("m_infoTableView", data.quizInfo)
end

function WorldCraftQuizNode:updateHistoryView(paramsDict)
    local data = dictToLuaTable(paramsDict)
    self.ui:setTableViewDataSource("m_historyTableView", data.history)
end

function WorldCraftQuizNode:onClickCurQuiz()
    self.ui.m_curQuizBtn:setEnabled(false)
    self.ui.m_historyQuizBtn:setEnabled(true)
    self.ui.m_infoTableView:setVisible(true)
    self.ui.m_historyTableView:setVisible(false)
    self.quizCtrl:getQuizInfo()
end

function WorldCraftQuizNode:onClickHistoryQuiz()
    self.ui.m_curQuizBtn:setEnabled(true)
    self.ui.m_historyQuizBtn:setEnabled(false)
    self.ui.m_infoTableView:setVisible(false)
    self.ui.m_historyTableView:setVisible(true)
    self.quizCtrl:getQuizHistory()
end

return WorldCraftQuizNode