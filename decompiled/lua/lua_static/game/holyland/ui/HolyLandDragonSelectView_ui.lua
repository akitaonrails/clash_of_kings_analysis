----------------------------
-- Author: Elex
-- Date: 2025-05-14 Wednesday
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
local HolyLandDragonSelectView_ui = class("HolyLandDragonSelectView_ui")

--#ui propertys


--#function
function HolyLandDragonSelectView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandDragonSelectView_ui.new()
	CustomUtility:LoadUi("HolyLandDragonSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandDragonSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandDragonSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandDragonSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandDragonSelectView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return HolyLandDragonSelectView_ui

