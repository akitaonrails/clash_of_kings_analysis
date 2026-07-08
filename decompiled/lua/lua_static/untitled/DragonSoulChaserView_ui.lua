----------------------------
-- Author: Elex
-- Date: 2019-07-17 Wednesday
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
local DragonSoulChaserView_ui = class("DragonSoulChaserView_ui")

--#ui propertys


--#function
function DragonSoulChaserView_ui:create(owner, viewType, paramTable)
	local ret = DragonSoulChaserView_ui.new()
	CustomUtility:LoadUi("DragonSoulChaserView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSoulChaserView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9461029")
	LabelSmoker:setText(self.m_sTitle1, "221100")
	LabelSmoker:setText(self.m_sTitle2, "221101")
	LabelSmoker:setText(self.m_sTitle3, "221102")
end

function DragonSoulChaserView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSoulChaserView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSoulChaserView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function DragonSoulChaserView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

return DragonSoulChaserView_ui

