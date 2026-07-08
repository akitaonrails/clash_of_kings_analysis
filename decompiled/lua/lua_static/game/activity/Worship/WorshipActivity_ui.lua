----------------------------
-- Author: Elex
-- Date: 2023-04-19 Wednesday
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
local WorshipActivity_ui = class("WorshipActivity_ui")

--#ui propertys


--#function
function WorshipActivity_ui:create(owner, viewType, paramTable)
	local ret = WorshipActivity_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorshipActivity.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorshipActivity_ui:initLang()
end

function WorshipActivity_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorshipActivity_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorshipActivity_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function WorshipActivity_ui:onClickBtnCall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCall", pSender, event)
end

function WorshipActivity_ui:onClickBtnSacrifice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSacrifice", pSender, event)
end

return WorshipActivity_ui

