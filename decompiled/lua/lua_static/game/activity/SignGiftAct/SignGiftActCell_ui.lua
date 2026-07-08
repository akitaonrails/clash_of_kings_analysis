----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local SignGiftActCell_ui = class("SignGiftActCell_ui")

--#ui propertys


--#function
function SignGiftActCell_ui:create(owner, viewType, paramTable)
	local ret = SignGiftActCell_ui.new()
	CustomUtility:LoadUi("SignGiftActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SignGiftActCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF72, "108805")
	LabelSmoker:setText(self.m_pLabelTTF73, "108805")
	ButtonSmoker:setText(self.m_btnReward, "9480101")
end

function SignGiftActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SignGiftActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SignGiftActCell_ui:onClickBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuy", pSender, event)
end

function SignGiftActCell_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function SignGiftActCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbPay", "game.activity.SignGiftAct.SignGiftActRewardCell", 0, 3, "SignGiftActRewardCell")
	TableViewSmoker:createView(self, "m_tbFree", "game.activity.SignGiftAct.SignGiftActRewardCell", 0, 1, "SignGiftActRewardCell")
end

function SignGiftActCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SignGiftActCell_ui

