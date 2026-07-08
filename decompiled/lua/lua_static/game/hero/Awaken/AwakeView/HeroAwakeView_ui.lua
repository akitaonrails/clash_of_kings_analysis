----------------------------
-- Author: Elex
-- Date: 2025-06-24 Tuesday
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
local HeroAwakeView_ui = class("HeroAwakeView_ui")

--#ui propertys


--#function
function HeroAwakeView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroAwakeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroAwakeView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "683451")
	LabelSmoker:setText(self.m_splitText, "683459")
	LabelSmoker:setText(self.m_replayLabel, "683476")
	LabelSmoker:setText(self.m_lblDes2, "101093")
	ButtonSmoker:setText(self.m_awakeBtn_2, "683454")
	ButtonSmoker:setText(self.m_awakeBtn_1, "683453")
	ButtonSmoker:setText(self.m_awakeBtn_0, "683452")
	ButtonSmoker:setText(self.m_awakeBtn, "683471")
	ButtonSmoker:setText(self.m_btnOneDollar, "26")
	ButtonSmoker:setText(self.m_jumpTrainBtn, "683511")
	ButtonSmoker:setText(self.m_btnConfirmOneDollar, "683471")
end

function HeroAwakeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakeView_ui:onClickAwake_2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAwake_2", pSender, event)
end

function HeroAwakeView_ui:onClickAwake_1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAwake_1", pSender, event)
end

function HeroAwakeView_ui:onClickAwake_0(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAwake_0", pSender, event)
end

function HeroAwakeView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function HeroAwakeView_ui:onClickBtnSkin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkin", pSender, event)
end

function HeroAwakeView_ui:onClickBtnTrain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTrain", pSender, event)
end

function HeroAwakeView_ui:onClickAddMat1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddMat1", pSender, event)
end

function HeroAwakeView_ui:onClickAddMat2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddMat2", pSender, event)
end

function HeroAwakeView_ui:onClickAddMat3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddMat3", pSender, event)
end

function HeroAwakeView_ui:onClickAddMat4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddMat4", pSender, event)
end

function HeroAwakeView_ui:onClickDoAwake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDoAwake", pSender, event)
end

function HeroAwakeView_ui:onClickOneDollar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOneDollar", pSender, event)
end

function HeroAwakeView_ui:onClickJumpTrain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJumpTrain", pSender, event)
end

function HeroAwakeView_ui:onClickReplay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReplay", pSender, event)
end

function HeroAwakeView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function HeroAwakeView_ui:onClickConfirmOneDollar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirmOneDollar", pSender, event)
end

function HeroAwakeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.Awaken.AwakeView.HeroAwakePropertyCell", 1, 3, "HeroAwakePropertyCell")
end

function HeroAwakeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroAwakeView_ui

