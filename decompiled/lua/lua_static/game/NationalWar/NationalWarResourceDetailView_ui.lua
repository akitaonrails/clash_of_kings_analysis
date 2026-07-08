----------------------------
-- Author: Elex
-- Date: 2019-05-27 Monday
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
local NationalWarResourceDetailView_ui = class("NationalWarResourceDetailView_ui")

--#ui propertys


--#function
function NationalWarResourceDetailView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarResourceDetailView_ui.new()
	CustomUtility:LoadUi("NationalWarResourceDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarResourceDetailView_ui:initLang()
end

function NationalWarResourceDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarResourceDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarResourceDetailView_ui

