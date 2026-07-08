-- @Author: yanwei
-- @Date:   2020-07-22 10:35:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-07-23 11:46:55
--选择属性转移的装备 cell
local EquipmentDMSelectCell = class('EquipmentDMSelectCell', CCTableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentDMSelectCell:create( callback )
	local view = EquipmentDMSelectCell.new()
	CCBLoadFile('NewEquipmentDMSelectCell', view)
	if view:initView(callback) then
		return view
	end
end

function EquipmentDMSelectCell:initView( callback )
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:registerTouchFuncs()
    self.callback = callback
    self.m_openTabs = {}
    self.m_pros = {}

    CCCommonUtilsForLua:setButtonTitle(self.m_putOnBtn, getLang('10200271'))--10200271=放置
	return true
end

function EquipmentDMSelectCell:registerTouchFuncs()
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchNode:registerScriptTouchHandler(onTouch)
    self.m_touchNode:setTouchEnabled(true)
    self.m_touchNode:setSwallowsTouches(false)
end

function EquipmentDMSelectCell:onTouchBegan( x, y )
    self.m_startTouchPt = cc.p(x, y)
	self._isTouchBegan = isTouchInside(self.m_touchNode,x,y)
	return self._isTouchBegan
end

function EquipmentDMSelectCell:onTouchMoved( x, y )

end

function EquipmentDMSelectCell:onTouchEnded( x, y )
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    
	if self._isTouchBegan and isTouchInside(self.m_touchNode,x,y) then
		self:onTouchCell()
	end
end

function EquipmentDMSelectCell:refreshCell( info, idx, opens )
	-- 刷新cell
    self.equipInfo = info
    local minfo = info
    self.m_openTabs = opens
    self.m_uuid = info:call('getUuid')

    --展开处理
    local size = self.ccbNode:getContentSize()
    if self.m_openTabs[self.m_uuid] then
        self.m_msgNode:setVisible(true)
        self.ccbNode:setContentSize(cc.size(size.width, 460))
        self.m_touchNode:setContentSize(cc.size(size.width, 460))
        self.m_mainNode:setPositionY(298)

        --属性设置
        local isCanStrength = minfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
        local diags = minfo:getProperty('showDias')
        local height = 0

        local effectMap = {}
        for i, diag in ipairs(diags) do
            local strengthLevel = 0
            if(isCanStrength) then
                strengthLevel = minfo:call('getStrengthLevel') 
            end
            local tmpInfo = minfo:call('getBuffStr', i, strengthLevel);
            table.insert(effectMap, {name = getLang(diag), value = tmpInfo})
        end

        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local eHole = {}
            local eGems = {}
            eHole = EquipmentGemController:getEquipHoles(self.equipInfo:call("getHoles"))
            eGems = EquipmentGemController:getEquipGems(self.equipInfo:call("getGems"))
        
            for i = 1, 3 do
                if eHole[i] and eGems[i] then
                    table.insert(effectMap, {name = getLang(eGems[i].effect_dialog), value = EquipmentGemController:getGemEffectValue(eGems[i], true)})
                end
            end
        end

        for i, effect in ipairs(effectMap) do
            local item = self.m_pros[i]
            if not item then
                item = Drequire('game.equipment.EquipmentDetailMove.EquipmentDMProsItem'):create()
                item:setParams({width = 350, scale = 0.8})
                self.m_nodePros:addChild(item)
                self.m_pros[i] = item
            end
            item:setVisible(true)
            height = height-item:getBoundingBox().height
            item:setPositionY(height)
            item:refresh(effect)
        end

        if #self.m_pros > #effectMap then
            for i=#effectMap, #self.m_pros do
                self.m_pros[i]:setVisible(false)
            end
        end
    else
        self.m_msgNode:setVisible(false)
        self.ccbNode:setContentSize(cc.size(size.width, 230))
        self.m_touchNode:setContentSize(cc.size(size.width, 230))
        self.m_mainNode:setPositionY(66)
    end
    --基本设置
    self.m_picNode:removeAllChildren()
    local dict = CCDictionary:create()
    dict:setObject(self.m_picNode, "node");
    local dict2 = CCDictionary:create()
    dict2:setObject(CCString:create(self.m_uuid), "eUuid")
    dict2:setObject(CCString:create("100"), "size")
    dict2:setObject(CCString:create("1"), "noStrengthLv");
    dict:setObject(dict2, "data")
    Drequire("game.equipment.EquipmentIcon"):create(dict)

    local nameStr = _lang(minfo:call('getName'))
    if(minfo:call('getStrengthLevel')>0 and isFunOpenByKey("equipment_strengthen"))then
        nameStr = nameStr..'+'..minfo:call('getStrengthLevel')
    end
    self.m_nameLabel:setString(nameStr)
    if (minfo:call('getSuitId') == 0 or not isFunOpenByKey("suit")) then
    
        self.m_lvLabel:setString(_lang("102203").." "..minfo:call('getLevel'))
        self.m_suitBtn:setVisible(false)
    else 
        self.m_lvLabel:setString(_lang("102203").. " "..minfo:call('getLevel'))
        self.m_suitBtn:setVisible(true)
    end
    self.m_heroNode1:setVisible(false)
end

function EquipmentDMSelectCell:onTouchCell(  )
	-- 点击cell
    self.m_openTabs[self.m_uuid] = not self.m_openTabs[self.m_uuid]
    gNotifierCenter:trigger(Events.EquipmentDMSelectCell)
end

function EquipmentDMSelectCell:onClickSuitBtn(  )
    -- 点击套装
    EquipmentController:openSuitDetail(self.equipInfo:call('getSuitId'),self.equipInfo:call('getHeroId'))
end

function EquipmentDMSelectCell:onClickSelect(  )
    -- 选择
    PopupViewController:call("goBackPopupView")
    if self.callback then
        self.callback(self.equipInfo)
    end
end

function EquipmentDMSelectCell:onEnter(  )
	
end

function EquipmentDMSelectCell:onExit(  )
	
end

return EquipmentDMSelectCell