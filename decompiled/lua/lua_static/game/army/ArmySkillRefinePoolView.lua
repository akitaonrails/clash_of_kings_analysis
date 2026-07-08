-- 士兵重训技能池view
local ArmyUpController = require("game.army.ArmyController")

local ArmySkillRefinePoolView = class("ArmySkillRefinePoolView", function()
    return PopupBaseView:create()
end)
ArmySkillRefinePoolView.__index = ArmySkillRefinePoolView

function ArmySkillRefinePoolView.create( armyType)
	local view = ArmySkillRefinePoolView.new()
	Drequire("game.army.ArmySkillRefinePoolView_ui"):create(view, 0)

	if view:initView(armyType) == false then
		return nil
	end
  	return view
end

function ArmySkillRefinePoolView:initView(armyType)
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

	self.armyType = armyType
	self.triggerNum = ArmyController.triggerNum
	self.ui.m_titleLabel:setString(ArmyController:getArmySeniorUpTitle(2, armyType))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("151774"))	
	for k=1, 3 do
		self.ui["m_lblNum" .. k]:setString(k)
		self.ui["m_sprBg" .. k]:setVisible(k == self.triggerNum)
	end
	self:refreshView()

	return true
end

function ArmySkillRefinePoolView:refreshView()
	ArmyController:setHighTrainEffectChooseArr(ArmyController.allAttributeArray or {})
	local temp = ArmyController.allAttributeArray or {}
	local source = {}
	table.sort(temp, function (a, b)
		return atoi(a.index) < atoi(b.index)
	end)
	local oneData = {}
    for i=1, #temp do
		local insertData = clone(temp[i])
		insertData.fn = function ()
			insertData.isChoose = insertData.isChoose == "0" and "1" or "0"
		end
        if i % 2 == 0 then
            table.insert( oneData, #oneData+1, insertData)
            table.insert( source, #source+1, oneData)
            oneData = {}
        else
            table.insert( oneData, #oneData+1, insertData)
            if i == #temp then
                table.insert( source, #source+1, oneData)
            end
        end
    end
	self.ui:setTableViewDataSource("m_tableview", source)
end

function ArmySkillRefinePoolView:onOkButtonClick()
	local chooseStr = self:getChooseEffect()
	if chooseStr == "" then
		LuaController:flyHint("", "", getLang("52246657"))
		return
	end
	ArmyController:reqSeniorRedefineAutoData(self.armyType, chooseStr, self.triggerNum)
	PopupViewController:call("removePopupView", self)
end

function ArmySkillRefinePoolView:onClickNum(pSender, event)
	local chooseStr = self:getChooseEffect()
	if chooseStr == "" then
		LuaController:flyHint("", "", getLang("52246657"))
		return
	end
	local tag = pSender:getTag()
	for k=1, 3 do
		self.ui["m_sprBg" .. k]:setVisible(k == tag)
	end
	self.triggerNum = tag
end

function ArmySkillRefinePoolView:getChooseEffect()
	local chooseStr = ""
	local tbl = {}
	for k, v in pairs(ArmyController.chooseEffectArr or {}) do
		if v.isChoose == true then
			table.insert(tbl, v.effectId)
		end
	end
	if not table.isNilOrEmpty(tbl) then
		chooseStr = table.concat(tbl, ";")
	end
	return chooseStr
end

function ArmySkillRefinePoolView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ArmySkillRefinePoolView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		PopupViewController:call("removePopupView", self)
	end
end


return ArmySkillRefinePoolView