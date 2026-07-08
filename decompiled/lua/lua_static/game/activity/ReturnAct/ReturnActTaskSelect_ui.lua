----------------------------
-- Author: Elex
-- Date: 2022-06-16 Thursday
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
local ReturnActTaskSelect_ui = class("ReturnActTaskSelect_ui")

--#ui propertys


--#function
function ReturnActTaskSelect_ui:create(owner, viewType, paramTable)
	local ret = ReturnActTaskSelect_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ReturnActTaskSelect.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReturnActTaskSelect_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52247457")
	LabelSmoker:setText(self.m_lb2, "52247465")
	LabelSmoker:setText(self.m_lb3, "52247466")
	LabelSmoker:setText(self.m_lb4, "52247467")
	LabelSmoker:setText(self.m_lb5, "52247468")
	LabelSmoker:setText(self.m_lb5, "52247469")
end

function ReturnActTaskSelect_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActTaskSelect_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReturnActTaskSelect_ui:onClickBtnSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelect", pSender, event)
end

return ReturnActTaskSelect_ui

