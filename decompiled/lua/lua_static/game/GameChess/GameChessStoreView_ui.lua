----------------------------
-- Author: Elex
-- Date: 2021-06-18 Friday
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
local GameChessStoreView_ui = class("GameChessStoreView_ui")

--#ui propertys


--#function
function GameChessStoreView_ui:create(owner, viewType, paramTable)
	local ret = GameChessStoreView_ui.new()
	CustomUtility:LoadUi("GameChessStoreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GameChessStoreView_ui:initLang()
end

function GameChessStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameChessStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbStore", "game.GameChess.GameChessStoreCell", 1, 2, "GameChessStoreCell")
end

function GameChessStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GameChessStoreView_ui

