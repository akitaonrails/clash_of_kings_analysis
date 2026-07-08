----------------------------
-- Author: Elex
-- Date: 2020-08-25 Tuesday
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
local ReviveOpenView_ui = class("ReviveOpenView_ui")

--#ui propertys


--#function
function ReviveOpenView_ui:create(owner, viewType, paramTable)
	local ret = ReviveOpenView_ui.new()
	CustomUtility:LoadUi("ReviveOpenLuaView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReviveOpenView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle2, "145032")
	LabelSmoker:setText(self.m_labelTitle, "114350")
	LabelSmoker:setText(self.m_lableDes, "550013")
	ButtonSmoker:setText(self.m_btnIn, "145009")
end

function ReviveOpenView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveOpenView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveOpenView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ReviveOpenView_ui:onClickReviveSoldiers(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReviveSoldiers", pSender, event)
end

function ReviveOpenView_ui:onClickBuyGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyGoods", pSender, event)
end

function ReviveOpenView_ui:onClickGoHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoHall", pSender, event)
end

function ReviveOpenView_ui:onClickReviveRecords(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReviveRecords", pSender, event)
end

return ReviveOpenView_ui

