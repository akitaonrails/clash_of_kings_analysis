----------------------------
-- Author: Elex
-- Date: 2022-03-04 Friday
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
local BlindBoxAtlasView_ui = class("BlindBoxAtlasView_ui")

--#ui propertys


--#function
function BlindBoxAtlasView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxAtlasView_ui.new()
	CustomUtility:LoadUi("BlindBoxAtlasView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxAtlasView_ui:initLang()
end

function BlindBoxAtlasView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxAtlasView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxAtlasView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxAtlasView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return BlindBoxAtlasView_ui

