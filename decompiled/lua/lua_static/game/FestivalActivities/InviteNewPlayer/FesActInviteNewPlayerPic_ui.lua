----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local FesActInviteNewPlayerPic_ui = class("FesActInviteNewPlayerPic_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerPic_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerPic_ui.new()
	CustomUtility:LoadUi("FesActInviteNewPlayerPic.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FesActInviteNewPlayerPic_ui:initLang()
	LabelSmoker:setText(self.m_leftLabelD, "9700318")
	LabelSmoker:setText(self.m_upLabel, "9700317")
	LabelSmoker:setText(self.m_pLabelTTF27, "9700316")
	ButtonSmoker:setText(self.m_copyBtn, "9700320")
	ButtonSmoker:setText(self.m_shareBtn, "9700321")
	ButtonSmoker:setText(self.m_bindBtn, "105231")
end

function FesActInviteNewPlayerPic_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerPic_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FesActInviteNewPlayerPic_ui:onClickCopyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCopyBtn", pSender, event)
end

function FesActInviteNewPlayerPic_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

function FesActInviteNewPlayerPic_ui:onClickBindBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBindBtn", pSender, event)
end

function FesActInviteNewPlayerPic_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

return FesActInviteNewPlayerPic_ui

