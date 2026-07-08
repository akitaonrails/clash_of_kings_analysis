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
local KnightActRankView_ui = class("KnightActRankView_ui")

--#ui propertys


--#function
function KnightActRankView_ui:create(owner, viewType, paramTable)
	local ret = KnightActRankView_ui.new()
	CustomUtility:LoadUi("KnightActRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KnightActRankView_ui:initLang()
end

function KnightActRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KnightActRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KnightActRankView_ui:onClickLocalPlayerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalPlayerBtn", pSender, event)
end

function KnightActRankView_ui:onClickAllPlayerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllPlayerBtn", pSender, event)
end

function KnightActRankView_ui:onClickServerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickServerBtn", pSender, event)
end

function KnightActRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.knightActivity.rank.KnightActRankPlayerCell", 1, 10, "KnightActRankPlayerCell")
end

function KnightActRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KnightActRankView_ui

