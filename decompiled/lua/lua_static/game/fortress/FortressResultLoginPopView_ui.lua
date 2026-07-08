----------------------------
-- Author: Elex
-- Date: 2020-12-29 Tuesday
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
local FortressResultLoginPopView_ui = class("FortressResultLoginPopView_ui")

--#ui propertys


--#function
function FortressResultLoginPopView_ui:create(owner, viewType, paramTable)
	local ret = FortressResultLoginPopView_ui.new()
	CustomUtility:LoadUi("FortressResultLoginPopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortressResultLoginPopView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "170108")
	ButtonSmoker:setText(self.m_btn1, "106228")
end

function FortressResultLoginPopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressResultLoginPopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FortressResultLoginPopView_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return FortressResultLoginPopView_ui

