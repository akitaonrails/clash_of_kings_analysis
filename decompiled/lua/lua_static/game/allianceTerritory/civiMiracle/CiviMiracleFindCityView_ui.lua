----------------------------
-- Author: Elex
-- Date: 2018-07-25 Wednesday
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
local CiviMiracleFindCityView_ui = class("CiviMiracleFindCityView_ui")

--#ui propertys


--#function
function CiviMiracleFindCityView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleFindCityView_ui.new()
	CustomUtility:LoadUi("CiviMiracleFindCityView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleFindCityView_ui:initLang()
end

function CiviMiracleFindCityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleFindCityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleFindCityView_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

function CiviMiracleFindCityView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return CiviMiracleFindCityView_ui

