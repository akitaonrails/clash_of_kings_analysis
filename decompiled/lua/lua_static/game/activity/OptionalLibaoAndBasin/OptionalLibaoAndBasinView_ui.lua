----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local OptionalLibaoAndBasinView_ui = class("OptionalLibaoAndBasinView_ui")

--#ui propertys


--#function
function OptionalLibaoAndBasinView_ui:create(owner, viewType, paramTable)
	local ret = OptionalLibaoAndBasinView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("OptionalLibaoAndBasinView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OptionalLibaoAndBasinView_ui:initLang()
end

function OptionalLibaoAndBasinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OptionalLibaoAndBasinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OptionalLibaoAndBasinView_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function OptionalLibaoAndBasinView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return OptionalLibaoAndBasinView_ui

