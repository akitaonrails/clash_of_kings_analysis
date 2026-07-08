----------------------------
-- Author: Elex
-- Date: 2018-08-13 Monday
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
local CakeView_ui = class("CakeView_ui")

--#ui propertys


--#function
function CakeView_ui:create(owner, viewType, paramTable)
	local ret = CakeView_ui.new()
	CustomUtility:LoadUi("CakeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CakeView_ui:initLang()
end

function CakeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CakeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CakeView_ui:onClickDonateAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateAll", pSender, event)
end

function CakeView_ui:onDonateRedClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateRedClick", pSender, event)
end

function CakeView_ui:onDonateGreenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateGreenClick", pSender, event)
end

function CakeView_ui:onDonateYellowClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateYellowClick", pSender, event)
end

return CakeView_ui

