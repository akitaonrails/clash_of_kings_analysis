----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local NewUserPayCell_ui = class("NewUserPayCell_ui")

--#ui propertys


--#function
function NewUserPayCell_ui:create(owner, viewType, paramTable)
	local ret = NewUserPayCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("NewUserPayCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewUserPayCell_ui:initLang()
end

function NewUserPayCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewUserPayCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewUserPayCell_ui:onControlButton54(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton54", pSender, event)
end

function NewUserPayCell_ui:onClickCostBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCostBtn", pSender, event)
end

function NewUserPayCell_ui:onClickTaskRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskRwd", pSender, event)
end

function NewUserPayCell_ui:onClickLibaoRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLibaoRwd", pSender, event)
end

function NewUserPayCell_ui:onBtnGetAllRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllRwd", pSender, event)
end

function NewUserPayCell_ui:onControlButton54(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton54", pSender, event)
end

return NewUserPayCell_ui

