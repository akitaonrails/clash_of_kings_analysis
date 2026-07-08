----------------------------
-- Author: Elex
-- Date: 2019-10-08 Tuesday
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
local NationalWarBuffTowerDetailView_ui = class("NationalWarBuffTowerDetailView_ui")

--#ui propertys


--#function
function NationalWarBuffTowerDetailView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuffTowerDetailView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NationalWarBuffTowerDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarBuffTowerDetailView_ui:initLang()
end

function NationalWarBuffTowerDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuffTowerDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarBuffTowerDetailView_ui

