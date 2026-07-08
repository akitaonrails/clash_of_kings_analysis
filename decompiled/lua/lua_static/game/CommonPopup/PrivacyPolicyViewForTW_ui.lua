----------------------------
-- Author: Elex
-- Date: 2021-07-14 Wednesday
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
local PrivacyPolicyViewForTW_ui = class("PrivacyPolicyViewForTW_ui")

--#ui propertys


--#function
function PrivacyPolicyViewForTW_ui:create(owner, viewType, paramTable)
	local ret = PrivacyPolicyViewForTW_ui.new()
	CustomUtility:LoadUi("PrivacyPolicyViewForTW.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PrivacyPolicyViewForTW_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52228071")
	LabelSmoker:setText(self.m_descLabel, "52228072")
	LabelSmoker:setText(self.m_privacyLabel, "52228073")
	LabelSmoker:setText(self.m_userLabel, "52228074")
	ButtonSmoker:setText(self.m_btnOK, "682059")
end

function PrivacyPolicyViewForTW_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PrivacyPolicyViewForTW_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PrivacyPolicyViewForTW_ui:onClickPrivacy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPrivacy", pSender, event)
end

function PrivacyPolicyViewForTW_ui:onClickPrivacyDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPrivacyDetail", pSender, event)
end

function PrivacyPolicyViewForTW_ui:onClickUser(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUser", pSender, event)
end

function PrivacyPolicyViewForTW_ui:onClickUserDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUserDetail", pSender, event)
end

function PrivacyPolicyViewForTW_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return PrivacyPolicyViewForTW_ui

