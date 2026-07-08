----------------------------
-- Author: Elex
-- Date: 2018-08-09 Thursday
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
local FourthAnniversaryView_ui = class("FourthAnniversaryView_ui")

--#ui propertys


--#function
function FourthAnniversaryView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryView_ui.new()
	CustomUtility:LoadUi("FourthAnniversaryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversaryView_ui:initLang()
end

function FourthAnniversaryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryView_ui:onClickActivityBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActivityBtn1", pSender, event)
end

function FourthAnniversaryView_ui:onClickActivityBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActivityBtn2", pSender, event)
end

function FourthAnniversaryView_ui:onClickActivityBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActivityBtn3", pSender, event)
end

function FourthAnniversaryView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FourthAnniversaryView_ui

