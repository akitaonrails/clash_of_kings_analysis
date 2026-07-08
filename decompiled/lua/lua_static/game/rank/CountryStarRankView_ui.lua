----------------------------
-- Author: Elex
-- Date: 2020-07-23 Thursday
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
local CountryStarRankView_ui = class("CountryStarRankView_ui")

--#ui propertys


--#function
function CountryStarRankView_ui:create(owner, viewType, paramTable)
	local ret = CountryStarRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CountryStarRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CountryStarRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623985")
	LabelSmoker:setText(self.m_lblDes1, "138108")
end

function CountryStarRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CountryStarRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CountryStarRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function CountryStarRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CountryStarRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CountryStarRankView_ui:onClickAchieveReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAchieveReward", pSender, event)
end

function CountryStarRankView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function CountryStarRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.rank.CountryStarRankCell", 1, 5, "CountryStarRankCell")
end

function CountryStarRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CountryStarRankView_ui

