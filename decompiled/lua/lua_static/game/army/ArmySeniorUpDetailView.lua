-- 兵种高级进阶作用号详情界面
local ArmyUpController = require("game.army.ArmyController")

local ArmySeniorUpDetailView = class("ArmySeniorUpDetailView", function()
    return PopupBaseView:create()
end)
ArmySeniorUpDetailView.__index = ArmySeniorUpDetailView

------------------------------------------ ArmySeniorUpDetailView：主界面 Start --------------------------------------------
function ArmySeniorUpDetailView.create(type,  armyType )
	local view = ArmySeniorUpDetailView.new()
	Drequire("game.army.ArmySeniorUpDetailView_ui"):create(view, 0)

	if view:initView(type, armyType) == false then
		return nil
	end
  	return view
end

function ArmySeniorUpDetailView:initView(type, armyType)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)


	self.ui.m_titleLabel:setString(getLang('108730'))

	local effectData = {}
	self.armyType = armyType

	if type == 1 then -- 高级进阶
		self.ui.m_layer1:setVisible(true)
		self.ui.m_titleLabel2:setString(getLang('101552'))
		self.ui.m_Label1:setString(getLang('52246670'))
		self.ui.m_titleLabel3:setString(getLang("52246671"))
		effectData = self:getHighTrainEffectArr()
		self.ui:setTableViewDataSource("m_tableview1", effectData)
	else -- 高级重训
		self.ui.m_node2:setVisible(true)
		self.ui.m_layer2:setVisible(true)
		self.ui.m_layer3:setVisible(true)
		self.ui.m_titleLabel2:setString(getLang('52246680'))
		self.ui.m_Label1:setString(getLang('52246668'))
		self.ui.m_titleLabel3:setString(getLang("52246671"))
		self.ui.m_titleLabel4:setString(getLang('101553'))
		effectData = self:getHighRefineEffectArr()
		self.ui:setTableViewDataSource("m_tableview3", effectData)
		local effectData1 = self:getHighRefineLevelEffectArr()
		self.ui:setTableViewDataSource("m_tableview2", effectData1)
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("151774"))	--151774=确定

	

	return true
end

function ArmySeniorUpDetailView:onOkButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function ArmySeniorUpDetailView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ArmySeniorUpDetailView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onOkButtonClick()
	end
end

function ArmySeniorUpDetailView:getHighTrainEffectArr()
	local temp1 = ArmyController.armyHighStrenData[self.armyType]
	table.sort(temp1, function (a, b)
		return atoi(a.level) < atoi(b.level)
	end)
	local source = {}
	local temp2 = {}
	for k, v in ipairs(temp1 or {}) do
		if atoi(v.level) > 0 then
			local tbl1 = string.split(v.desc, "|")
			local addTbl = self:getAddTbl(temp2, tbl1)
			for kk, vv in ipairs(addTbl or {}) do
				local tbl2 = string.split(vv, ";")
				local tmp3 = {
					level = atoi(v.level),
					name = getLang(tbl2[1]),
					first = kk == 1,
					type = 2
				}
				table.insert(source, tmp3)
			end
			temp2 = tbl1
		end
	end
	return source
end

function ArmySeniorUpDetailView:getAddTbl(tbl1, tbl2)
	local addTbl = {}
	if #tbl2 > #tbl1 then
		for k=#tbl1+1, #tbl2 do
			table.insert(addTbl, tbl2[k])
		end
	end
	return addTbl
end

function ArmySeniorUpDetailView:getHighRefineEffectArr()
	local temp = ArmyController.armyHighTrainData[self.armyType]
	local highStrenLevel = ArmyController._dataOther[self.armyType].highStrenLevel
	
	local source = {}
	local totalWeight = 0
	for k, v in ipairs(temp or {}) do
        if highStrenLevel >= atoi(v.showLevelMin) then
			totalWeight = totalWeight + atoi(v.weight)
			local tbl1 = string.split(v.desc, ";")
			local tmp1 = {
				index = atoi(v.index),
				dialog = tbl1[1],
				weight = atoi(v.weight),
				type = 3
			}
			table.insert(source, tmp1)
		end
	end

	if totalWeight > 0 then
		for k, v in ipairs(source) do
			local rate = v.weight * 100 / totalWeight 
			v.name = getLang(v.dialog) .. string.format("%.2f%%", rate)
		end
		table.sort(source, function (a, b)
			return a.index < b.index
		end)
	end
	
	return source
end

function ArmySeniorUpDetailView:getHighRefineLevelEffectArr()
	local temp = ArmyController.armyHighTrainData[self.armyType]
	table.sort(temp, function (a, b)
		return atoi(a.showLevelMin) < atoi(b.showLevelMin)
	end)
	
	local source = {}
	local minLevel = -1
	for k, v in ipairs(temp or {}) do
		local tbl1 = string.split(v.desc, ";")
		local tmp1 = {
			index = atoi(v.index),
			name = getLang(tbl1[1]),
			level = atoi(v.showLevelMin),
			type = 2,
			first = false
		}
		if atoi(v.showLevelMin) > minLevel then
			tmp1.first = true
			minLevel = atoi(v.showLevelMin)
		end
		table.insert(source, tmp1)
	end
	
	return source
end

return ArmySeniorUpDetailView