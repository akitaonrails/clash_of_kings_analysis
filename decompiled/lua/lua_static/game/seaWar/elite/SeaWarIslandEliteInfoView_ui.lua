----------------------------
-- Author: Elex
-- Date: 2022-03-30 Wednesday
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
local SeaWarIslandEliteInfoView_ui = class("SeaWarIslandEliteInfoView_ui")

--#ui propertys


--#function
function SeaWarIslandEliteInfoView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarIslandEliteInfoView_ui.new()
	CustomUtility:LoadUi("SeaWarIslandEliteInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarIslandEliteInfoView_ui:initLang()
end

function SeaWarIslandEliteInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarIslandEliteInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarIslandEliteInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SeaWarIslandEliteInfoView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

function SeaWarIslandEliteInfoView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

function SeaWarIslandEliteInfoView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

function SeaWarIslandEliteInfoView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

return SeaWarIslandEliteInfoView_ui

