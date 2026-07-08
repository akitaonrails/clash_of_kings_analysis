----------------------------
-- Author: Elex
-- Date: 2021-12-07 Tuesday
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
local ChristmasSale2021Gift_ui = class("ChristmasSale2021Gift_ui")

--#ui propertys


--#function
function ChristmasSale2021Gift_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSale2021Gift_ui.new()
	CustomUtility:LoadUi("ChristmasSale2021Gift.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasSale2021Gift_ui:initLang()
end

function ChristmasSale2021Gift_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSale2021Gift_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSale2021Gift_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function ChristmasSale2021Gift_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTitleBtn", "game.activity.ChristmasSale2021.ChristmasSale2021GiftTitle", 0, 6, "ChristmasSale2021GiftTitle")
	TableViewSmoker:createView(self, "m_tbGift", "game.activity.ChristmasSale2021.ChristmasSale2021GiftCell", 1, 10, "ChristmasSale2021GiftCell")
end

function ChristmasSale2021Gift_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasSale2021Gift_ui

