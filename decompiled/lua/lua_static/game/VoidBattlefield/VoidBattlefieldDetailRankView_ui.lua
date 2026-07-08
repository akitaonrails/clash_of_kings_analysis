----------------------------
-- Author: Elex
-- Date: 2019-01-23 Wednesday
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
local VoidBattlefieldDetailRankView_ui = class("VoidBattlefieldDetailRankView_ui")

--#ui propertys


--#function
function VoidBattlefieldDetailRankView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldDetailRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("VoidBattlefieldDetailRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldDetailRankView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF17, "221128")
end

function VoidBattlefieldDetailRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldDetailRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldDetailRankView_ui:onSearchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchButtonClick", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onClickPicBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn1", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onRewardButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton1Click", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onClickPicBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn2", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onRewardButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton2Click", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onClickPicBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn3", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:onRewardButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton3Click", pSender, event)
end

function VoidBattlefieldDetailRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldDetailRankCell", 1, 10, "VoidBattlefieldDetailRankCell")
end

function VoidBattlefieldDetailRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldDetailRankView_ui

