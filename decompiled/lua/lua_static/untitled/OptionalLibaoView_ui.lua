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
local OptionalLibaoView_ui = class("OptionalLibaoView_ui")

--#ui propertys


--#function
function OptionalLibaoView_ui:create(owner, viewType, paramTable)
	local ret = OptionalLibaoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OptionalLibaoLayer.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OptionalLibaoView_ui:initLang()
	LabelSmoker:setText(self.m_buyOverTxt, "9461267")
end

function OptionalLibaoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OptionalLibaoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OptionalLibaoView_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

return OptionalLibaoView_ui

