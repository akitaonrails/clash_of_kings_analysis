--战技书 整本书的属性view

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local BattleBookAllAttrView = class("BattleBookAllAttrView", function( )
	  return PopupBaseView:create()
end)

function  BattleBookAllAttrView:ctor()
    self.config = BattleBookCtl:getConfig()
end

function BattleBookAllAttrView:create(bookInfo,aymyType)
	local view = BattleBookAllAttrView.new()
	Drequire("game.BattleBook.BattleBookAllAttrView_ui"):create(view, 0)
	if view:initNode(bookInfo,aymyType) then return view end
end

function BattleBookAllAttrView:initNode(bookInfo,aymyType) 
	local BattleBookConst = require("game.BattleBook.BattleBookConst")
	local effectIndex = bookInfo and bookInfo.effectIndex or "6"
	aymyType =  bookInfo and bookInfo.armyType or aymyType or 1
	local data = {}
	local advanceDesc = ""
	local attData = {}
	local maxGeneration = self.config:getMaxGeneration()
	for generation = 1, maxGeneration do
		local baseConfigs = self.config:getBaseConfigsByArmy(generation,aymyType)
		-- dump(baseConfigs, 'BattleBookAllAttrView baseConfigs:')
		for i,v in ipairs(baseConfigs) do
			local level = bookInfo and bookInfo.levels[tonumber(v.index)] or 0
			local upConfig = self.config:getUpConfigByLv(v.id,level) 
			-- dump(upConfig, 'BattleBookAllAttrView upConfig:')
			if v.skillType == BattleBookConst.SKILLTYPE.BASE then
				local effectDesc = self.config:getEffectConfig(upConfig)
				effectDesc.type = BattleBookConst.ATTRCELL.BOOK
				if  not attData[effectDesc.dialogId] then
					attData[effectDesc.dialogId] = effectDesc
				else
					local cellData = attData[effectDesc.dialogId]
					cellData.valueCfgNum = cellData.valueCfgNum + effectDesc.valueCfgNum
					cellData.value = DataController.LuaEffectController:getEffectFormatStr(cellData.effect,cellData.valueCfgNum)
				end
			else
				if effectIndex == v.index then -- 已激活
					local wearType = bookInfo and bookInfo.onType or BattleBookConst.WEARTYPE.HERO
					local effectDesc = self.config:getEffectConfig(upConfig,wearType)
					advanceDesc = effectDesc.dialog
				end
			end
		end
	end
	
	for key, v in pairs(attData) do
		table.insert(data,v)
	end
	-- dump(data, 'BattleBookAllAttrView m_tbAttr data:')
	self.ui:setTableViewDataSource("m_tbAttr",data)
    
	self.ui.m_lbAdvance:setString(advanceDesc)
	return true
end
function BattleBookAllAttrView:onClickClose()
	PopupViewController:call("removePopupView", self)
end
function BattleBookAllAttrView:onEnter( )
end
function BattleBookAllAttrView:onExit( )
end
return BattleBookAllAttrView
