----------------------------
-- Author: Elex
-- Date: 2024-06-24 Monday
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
local SkyCityTradeNumConfirm_ui = class("SkyCityTradeNumConfirm_ui")

--#ui propertys


--#function
function SkyCityTradeNumConfirm_ui:create(owner, viewType, paramTable)
	local ret = SkyCityTradeNumConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityTradeNumConfirm.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityTradeNumConfirm_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52691709")
	ButtonSmoker:setText(self.m_btnComfirm, "105260")
end

function SkyCityTradeNumConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityTradeNumConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCityTradeNumConfirm_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SkyCityTradeNumConfirm_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function SkyCityTradeNumConfirm_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SkyCityTradeNumConfirm_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return SkyCityTradeNumConfirm_ui

