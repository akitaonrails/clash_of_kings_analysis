----------------------------
-- Author: Elex
-- Date: 2020-11-25 Wednesday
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
local FestivalActDragonRankView_ui = class("FestivalActDragonRankView_ui")

--#ui propertys


--#function
function FestivalActDragonRankView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDragonRankView_ui.new()
	CustomUtility:LoadUi("FestivalActDragonRankView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActDragonRankView_ui:initLang()
	LabelSmoker:setText(self.m_rankTitle, "170902")
	LabelSmoker:setText(self.m_textTitle1, "165222")
	LabelSmoker:setText(self.m_textTitle3, "105300")
	LabelSmoker:setText(self.m_titleTxt, "108100")
end

function FestivalActDragonRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDragonRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDragonRankView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function FestivalActDragonRankView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function FestivalActDragonRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.FestivalActivities.FestivalActDragonRankCell", 1, 10, "FestivalActDragonRankCell")
end

function FestivalActDragonRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActDragonRankView_ui

