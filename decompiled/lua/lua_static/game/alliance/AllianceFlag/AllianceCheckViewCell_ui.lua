----------------------------
-- Author: Elex
-- Date: 2021-01-07 Thursday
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
local AllianceCheckViewCell_ui = class("AllianceCheckViewCell_ui")

--#ui propertys


--#function
function AllianceCheckViewCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceCheckViewCell_ui.new()
	CustomUtility:DoRes(205, true)
	CustomUtility:LoadUi("AllianceCheckViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceCheckViewCell_ui:initLang()
end

function AllianceCheckViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceCheckViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceCheckViewCell_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return AllianceCheckViewCell_ui

