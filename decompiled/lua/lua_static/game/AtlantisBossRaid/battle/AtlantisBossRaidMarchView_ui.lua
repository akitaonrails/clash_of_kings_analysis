----------------------------
-- Author: Elex
-- Date: 2022-11-24 Thursday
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
local AtlantisBossRaidMarchView_ui = class("AtlantisBossRaidMarchView_ui")

--#ui propertys


--#function
function AtlantisBossRaidMarchView_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidMarchView_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidMarchView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidMarchView_ui:initLang()
end

function AtlantisBossRaidMarchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidMarchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidMarchView_ui:onClickLvOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvOrder", pSender, event)
end

function AtlantisBossRaidMarchView_ui:onClickTypeOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeOrder", pSender, event)
end

function AtlantisBossRaidMarchView_ui:onClickNumOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumOrder", pSender, event)
end

function AtlantisBossRaidMarchView_ui:onClickDonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateBtn", pSender, event)
end

return AtlantisBossRaidMarchView_ui

