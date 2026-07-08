----------------------------
-- Author: Elex
-- Date: 2017-04-18 20:26:28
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
local Glory6Introduce5_ui = class("Glory6Introduce5_ui")

--#ui propertys


--#function
function Glory6Introduce5_ui:create(owner, viewType)
	local ret = Glory6Introduce5_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("Glory6Introduce5.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6Introduce5_ui:initLang()
end

function Glory6Introduce5_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6Introduce5_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6Introduce5_ui:onIntroBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtn1Click", pSender, event)
end

function Glory6Introduce5_ui:onIntroBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroBtn2Click", pSender, event)
end

function Glory6Introduce5_ui:onReturnBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnBtnClick", pSender, event)
end

return Glory6Introduce5_ui

