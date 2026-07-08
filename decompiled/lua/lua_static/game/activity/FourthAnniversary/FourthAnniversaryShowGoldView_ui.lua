----------------------------
-- Author: Elex
-- Date: 2018-08-11 Saturday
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
local FourthAnniversaryShowGoldView_ui = class("FourthAnniversaryShowGoldView_ui")

--#ui propertys


--#function
function FourthAnniversaryShowGoldView_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryShowGoldView_ui.new()
	CustomUtility:LoadUi("FourthAnniversaryShowGoldView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversaryShowGoldView_ui:initLang()
end

function FourthAnniversaryShowGoldView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryShowGoldView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FourthAnniversaryShowGoldView_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

return FourthAnniversaryShowGoldView_ui

