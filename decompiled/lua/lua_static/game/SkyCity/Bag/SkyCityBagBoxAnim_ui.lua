----------------------------
-- Author: Elex
-- Date: 2024-05-30 Thursday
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
local SkyCityBagBoxAnim_ui = class("SkyCityBagBoxAnim_ui")

--#ui propertys


--#function
function SkyCityBagBoxAnim_ui:create(owner, viewType, paramTable)
	local ret = SkyCityBagBoxAnim_ui.new()
	CustomUtility:LoadUi("SkyCityBagBoxAnim.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityBagBoxAnim_ui:initLang()
end

function SkyCityBagBoxAnim_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityBagBoxAnim_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityBagBoxAnim_ui

