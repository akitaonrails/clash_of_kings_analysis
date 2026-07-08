----------------------------
-- Author: Elex
-- Date: 2024-05-11 Saturday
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
local BlindBoxAtlasNewView_ui = class("BlindBoxAtlasNewView_ui")

--#ui propertys


--#function
function BlindBoxAtlasNewView_ui:create(owner, viewType, paramTable)
	local ret = BlindBoxAtlasNewView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BlindBoxAtlasNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BlindBoxAtlasNewView_ui:initLang()
end

function BlindBoxAtlasNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BlindBoxAtlasNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BlindBoxAtlasNewView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function BlindBoxAtlasNewView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return BlindBoxAtlasNewView_ui

