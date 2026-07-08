----------------------------
-- Author: Elex
-- Date: 2022-07-20 Wednesday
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
local FeiTestView_ui = class("FeiTestView_ui")

--#ui propertys


--#function
function FeiTestView_ui:create(owner, viewType, paramTable)
	local ret = FeiTestView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("FeiTestUI.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FeiTestView_ui:initLang()
end

function FeiTestView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FeiTestView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FeiTestView_ui

