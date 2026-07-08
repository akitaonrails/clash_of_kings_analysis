----------------------------
-- Author: Elex
-- Date: 2024-11-25 Monday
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
local NCPetConTractResultView_ui = class("NCPetConTractResultView_ui")

--#ui propertys


--#function
function NCPetConTractResultView_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractResultView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NCPetConTractResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetConTractResultView_ui:initLang()
	LabelSmoker:setText(self.m_lbExist, "52237127")
	LabelSmoker:setText(self.m_lblJump, "52237222")
	ButtonSmoker:setText(self.m_btnOK, "52133116")
end

function NCPetConTractResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NCPetConTractResultView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function NCPetConTractResultView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function NCPetConTractResultView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function NCPetConTractResultView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function NCPetConTractResultView_ui:onClickBtnAgain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAgain", pSender, event)
end

return NCPetConTractResultView_ui

