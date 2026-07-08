----------------------------
-- Author: Elex
-- Date: 2023-12-14 Thursday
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
local PVEBuildExchangeSubView_ui = class("PVEBuildExchangeSubView_ui")

--#ui propertys


--#function
function PVEBuildExchangeSubView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildExchangeSubView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PveBuildExchangeSubView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildExchangeSubView_ui:initLang()
	LabelSmoker:setText(self.m_lblDes, "52631175")
end

function PVEBuildExchangeSubView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildExchangeSubView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildExchangeSubView_ui:onclickbtn22(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclickbtn22", pSender, event)
end

function PVEBuildExchangeSubView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PVEBuildExchangeSubView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return PVEBuildExchangeSubView_ui

