----------------------------
-- Author: Elex
-- Date: 2019-02-14 Thursday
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
local WomensDayCakeStoreView_ui = class("WomensDayCakeStoreView_ui")

--#ui propertys


--#function
function WomensDayCakeStoreView_ui:create(owner, viewType, paramTable)
	local ret = WomensDayCakeStoreView_ui.new()
	CustomUtility:LoadUi("WomensDayCakeStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WomensDayCakeStoreView_ui:initLang()
	LabelSmoker:setText(self.m_labelNoCakeTip, "500038")
	LabelSmoker:setText(self.m_activityTitleR, "500040")
	LabelSmoker:setText(self.m_activityTitle, "500035")
	ButtonSmoker:setText(self.m_btnSend, "500043")
	ButtonSmoker:setText(self.m_btnEat, "500039")
end

function WomensDayCakeStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayCakeStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WomensDayCakeStoreView_ui:onMyRcvCakeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMyRcvCakeClick", pSender, event)
end

function WomensDayCakeStoreView_ui:onMyCakeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMyCakeClick", pSender, event)
end

function WomensDayCakeStoreView_ui:onSendBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendBtnClick", pSender, event)
end

function WomensDayCakeStoreView_ui:onEatBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEatBtnClick", pSender, event)
end

function WomensDayCakeStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.WomensDay.WomensDayCakeStoreCell", 1, 3, "WomensDayCakeStoreCell")
end

function WomensDayCakeStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WomensDayCakeStoreView_ui

