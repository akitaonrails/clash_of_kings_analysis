local NewBattleReportCommon = Drequire("game.NewBattleReport.NewBattleReportCommon")
local NewBattleReportDragonNode = class("NewBattleReportDragonNode", function() return cc.Layer:create() end )

function NewBattleReportDragonNode:create(parentView, isAtk, mailInfo)
    local view = NewBattleReportDragonNode.new()
    Drequire("game.NewBattleReport.NewBattleReportDragonNode_ui"):create(view)
    if view:initView(parentView, isAtk, mailInfo) then
        return view
    end
end

function NewBattleReportDragonNode:initView(parentView, isAtk, mailInfo)
	self.m_parentView = parentView
	for i=1,2 do
		for j=1,2 do
			local frame = CCLoadSprite:call("getSF", "longyu_icon_longyumige.png")
			self.ui["m_spDragonDLS"..i.."_"..j]:setSpriteFrame(frame)
			self.ui["m_spDragonDLS"..i.."_"..j]:setVisible(false)
			self:setDragonData(nil, i, j)
		end
	end
	if isAtk then
        self:setDragon(mailInfo:getProperty("atkDrag"), 1)
        self:setDragon(mailInfo:getProperty("defDrag"), 2)
    else
        self:setDragon(mailInfo:getProperty("atkDrag"), 2)
        self:setDragon(mailInfo:getProperty("defDrag"), 1)
    end
    return true
end

function NewBattleReportDragonNode:setDragon(data, index)
	if data then
		data = arrayToLuaTable(data)
		if data and #data > 0 then	
			data = data[1]
			self:setDragonData(data.dragonId, index, 1)
		end
	end
end

function NewBattleReportDragonNode:setDragonData(id, index1, index2)
	self.ui["m_nodeDragon"..index1.."_"..index2]:setVisible(false)
	self.ui["m_nodeEmpty"..index1.."_"..index2]:setVisible(true)
	if not id then
		return
	end
	local _baseId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new",id,"base_id")
	if _baseId then
		self.ui["m_nodeDragon"..index1.."_"..index2]:setVisible(true)
		self.ui["m_nodeEmpty"..index1.."_"..index2]:setVisible(false)

		local _picStr = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base",_baseId,"head_icon")..".png"
		local _headSpr = CCLoadSprite:createSprite(_picStr)
		CCCommonUtilsForLua:call('setSpriteMaxSize', _headSpr, 100)
		self.ui["m_picNode"..index1.."_"..index2]:removeAllChildren()
		self.ui["m_picNode"..index1.."_"..index2]:addChild(_headSpr)
		local bgType = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", _baseId, "color")
		local frame = CCLoadSprite:call("getSF", NewBattleReportCommon.HERO_BG[atoi(bgType) + 1])
		self.ui["m_cellBg"..index1.."_"..index2]:setSpriteFrame(frame)
	end
end

function NewBattleReportDragonNode:setDragonSpellBook(data, index1, index2)
	self.ui["m_spDragonDLS"..index1.."_"..index2]:setVisible(data ~= nil)
end

function NewBattleReportDragonNode:getHeight()
    return self.ui.m_nodeRoot:getContentSize().height
end

function NewBattleReportDragonNode:onClickShowSkill1()
	local posBtn = cc.p(self.ui.m_nodeDragonSkill1_1:getPosition())
	local nodePos = self.ui.m_nodeDragonSkill1_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonSkill(1, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowSkill2()
	local posBtn = cc.p(self.ui.m_nodeDragonSkill1_2:getPosition())
	local nodePos = self.ui.m_nodeDragonSkill1_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonSkill(1, 2, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowSkill3()
	local posBtn = cc.p(self.ui.m_nodeDragonSkill2_1:getPosition())
	local nodePos = self.ui.m_nodeDragonSkill2_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonSkill(2, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowSkill4()
	local posBtn = cc.p(self.ui.m_nodeDragonSkill2_2:getPosition())
	local nodePos = self.ui.m_nodeDragonSkill2_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonSkill(2, 2, posBtn, nodePos)
end

-----

function NewBattleReportDragonNode:onClickShowDragon1()
	local posBtn = cc.p(self.ui.m_nodeDragonIcon1_1:getPosition())
	local nodePos = self.ui.m_nodeDragonIcon1_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonEffect(1, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragon2()
	local posBtn = cc.p(self.ui.m_nodeDragonIcon1_2:getPosition())
	local nodePos = self.ui.m_nodeDragonIcon1_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonEffect(1, 2, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragon3()
	local posBtn = cc.p(self.ui.m_nodeDragonIcon2_1:getPosition())
	local nodePos = self.ui.m_nodeDragonIcon2_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonEffect(2, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragon4()
	local posBtn = cc.p(self.ui.m_nodeDragonIcon2_2:getPosition())
	local nodePos = self.ui.m_nodeDragonIcon2_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonEffect(2, 2, posBtn, nodePos)
end

----

function NewBattleReportDragonNode:onClickShowDragonDLS1()
	local posBtn = cc.p(self.ui.m_nodeDragonDLS1_1:getPosition())
	local nodePos = self.ui.m_nodeDragonDLS1_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonDLSEffect(1, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragonDLS2()
	local posBtn = cc.p(self.ui.m_nodeDragonDLS1_2:getPosition())
	local nodePos = self.ui.m_nodeDragonDLS1_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonDLSEffect(1, 2, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragonDLS3()
	local posBtn = cc.p(self.ui.m_nodeDragonDLS2_1:getPosition())
	local nodePos = self.ui.m_nodeDragonDLS2_1:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonDLSEffect(2, 1, posBtn, nodePos)
end

function NewBattleReportDragonNode:onClickShowDragonDLS4()
	local posBtn = cc.p(self.ui.m_nodeDragonDLS2_2:getPosition())
	local nodePos = self.ui.m_nodeDragonDLS2_2:getParent():convertToWorldSpace(posBtn)
    self.m_parentView:showDragonDLSEffect(2, 2, posBtn, nodePos)
end

return NewBattleReportDragonNode