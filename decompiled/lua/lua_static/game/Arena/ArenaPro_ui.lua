----------------------------
-- Author: Elex
-- Date: 2017-03-27 18:41:11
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
local ArenaPro_ui = class("ArenaPro_ui")

--#ui propertys


--#function
function ArenaPro_ui:create(owner)
	local ret = ArenaPro_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("ArenaPro.ccbi", ret, owner)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArenaPro_ui:initLang()
end

function ArenaPro_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArenaPro_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArenaPro_ui

