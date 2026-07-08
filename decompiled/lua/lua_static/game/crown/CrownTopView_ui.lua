----------------------------
-- Author: Elex
-- Date: 2023-08-14 Monday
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
local CrownTopView_ui = class("CrownTopView_ui")

--#ui propertys


--#function
function CrownTopView_ui:create(owner, viewType, paramTable)
	local ret = CrownTopView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("CrownTopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownTopView_ui:initLang()
end

function CrownTopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownTopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrownTopView_ui

