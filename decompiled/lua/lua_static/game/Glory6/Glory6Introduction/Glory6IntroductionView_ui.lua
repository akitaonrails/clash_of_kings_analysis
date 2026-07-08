----------------------------
-- Author: Elex
-- Date: 2018-12-19 Wednesday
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
local Glory6IntroductionView_ui = class("Glory6IntroductionView_ui")

--#ui propertys


--#function
function Glory6IntroductionView_ui:create(owner, viewType, paramTable)
	local ret = Glory6IntroductionView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("Glory6IntroductionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6IntroductionView_ui:initLang()
end

function Glory6IntroductionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6IntroductionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6IntroductionView_ui:onNextBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNextBtnClick", pSender, event)
end

return Glory6IntroductionView_ui

