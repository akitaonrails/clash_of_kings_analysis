----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local HeiqishiCell_ui = class("HeiqishiCell_ui")

--#ui propertys


--#function
function HeiqishiCell_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeiqishiCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeiqishiCell_ui:initLang()
end

function HeiqishiCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiCell_ui:onClickBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxBtn", pSender, event)
end

return HeiqishiCell_ui

