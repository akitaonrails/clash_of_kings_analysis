----------------------------
-- Author: Elex
-- Date: 2021-01-13 Wednesday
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
local TenKingdomsSendView_ui = class("TenKingdomsSendView_ui")

--#ui propertys


--#function
function TenKingdomsSendView_ui:create(owner, viewType, paramTable)
	local ret = TenKingdomsSendView_ui.new()
	CustomUtility:DoRes(503, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TenKingdomsSendView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TenKingdomsSendView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52095503")
	LabelSmoker:setText(self.m_info1Label, "164251")
	LabelSmoker:setText(self.m_tNameLabel, "52095530")
	LabelSmoker:setText(self.m_tServerLabel, "52095544")
	LabelSmoker:setText(self.m_noneTxt, "195029")
	ButtonSmoker:setText(self.m_btn2, "52095521")
	ButtonSmoker:setText(self.m_btn1, "52095520")
end

function TenKingdomsSendView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TenKingdomsSendView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TenKingdomsSendView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TenKingdomsSendView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TenKingdomsSendView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TenKingdomsSendView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbRank", "game.TenKingdoms.TenKingdomsRankCell", 1, 2, "TenKingdomsRankCell")
end

function TenKingdomsSendView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TenKingdomsSendView_ui

