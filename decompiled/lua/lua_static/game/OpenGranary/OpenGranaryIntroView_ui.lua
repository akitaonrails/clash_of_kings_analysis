----------------------------
-- Author: Elex
-- Date: 2020-01-15 Wednesday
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
local OpenGranaryIntroView_ui = class("OpenGranaryIntroView_ui")

--#ui propertys


--#function
function OpenGranaryIntroView_ui:create(owner, viewType, paramTable)
	local ret = OpenGranaryIntroView_ui.new()
	CustomUtility:LoadUi("OpenGranaryIntroView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OpenGranaryIntroView_ui:initLang()
end

function OpenGranaryIntroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OpenGranaryIntroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OpenGranaryIntroView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return OpenGranaryIntroView_ui

