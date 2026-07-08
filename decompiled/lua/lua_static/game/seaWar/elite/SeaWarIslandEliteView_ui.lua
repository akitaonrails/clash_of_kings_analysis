----------------------------
-- Author: Elex
-- Date: 2022-04-24 Sunday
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
local SeaWarIslandEliteView_ui = class("SeaWarIslandEliteView_ui")

--#ui propertys


--#function
function SeaWarIslandEliteView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarIslandEliteView_ui.new()
	CustomUtility:LoadUi("SeaWarIslandEliteView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarIslandEliteView_ui:initLang()
	LabelSmoker:setText(self.m_lblTips, "80000084")
	LabelSmoker:setText(self.m_titleTxt, "80000060")
end

function SeaWarIslandEliteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarIslandEliteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarIslandEliteView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function SeaWarIslandEliteView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function SeaWarIslandEliteView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

function SeaWarIslandEliteView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

function SeaWarIslandEliteView_ui:onClickBtnFun(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFun", pSender, event)
end

return SeaWarIslandEliteView_ui

