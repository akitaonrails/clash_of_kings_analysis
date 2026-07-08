----------------------------
-- Author: Elex
-- Date: 2024-12-18 Wednesday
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
local SkyCityOrnamentInfoNotSelf_ui = class("SkyCityOrnamentInfoNotSelf_ui")

--#ui propertys


--#function
function SkyCityOrnamentInfoNotSelf_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentInfoNotSelf_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityOrnamentInfoNotSelf.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentInfoNotSelf_ui:initLang()
end

function SkyCityOrnamentInfoNotSelf_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentInfoNotSelf_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityOrnamentInfoNotSelf_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return SkyCityOrnamentInfoNotSelf_ui

