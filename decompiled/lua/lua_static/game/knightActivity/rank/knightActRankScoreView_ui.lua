----------------------------
-- Author: Elex
-- Date: 2020-07-29 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local knightActRankScoreView_ui = class("knightActRankScoreView_ui")

--#ui propertys


--#function
function knightActRankScoreView_ui:create(owner, viewType, paramTable)
	local ret = knightActRankScoreView_ui.new()
	CustomUtility:LoadUi("knightActRankScoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function knightActRankScoreView_ui:initLang()
end

function knightActRankScoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function knightActRankScoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function knightActRankScoreView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function knightActRankScoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView2", "game.knightActivity.rank.knightActRankScoreCell", 1, 10, "knightActRankScoreCell")
end

function knightActRankScoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return knightActRankScoreView_ui

