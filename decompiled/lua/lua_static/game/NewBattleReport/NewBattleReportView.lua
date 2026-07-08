local Equip_posX = {
    left = 10,
    right = 105,
}

local Utils = Drequire('game.formationTrain.utils.Utils')
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
local MailBattleReportSummaryLayer = Drequire("game.Mail.MailBattleReportNode").MailBattleReportSummaryLayer
local NewBattleReportHeroNode = Drequire("game.NewBattleReport.NewBattleReportHeroNode")
local NewBattleReportDragonNode = Drequire("game.NewBattleReport.NewBattleReportDragonNode")
local NewBattleReportAttributeNode = Drequire("game.NewBattleReport.NewBattleReportAttributeNode")
local NewBattleReportLordNode = Drequire("game.NewBattleReport.NewBattleReportLordNode")
local NewBattleReportEquipment = Drequire("game.NewBattleReport.NewBattleReportEquipment")
local NewBattleReportModuleNode = Drequire("game.NewBattleReport.NewBattleReportModuleNode")
local NewBattleReportView = class("NewBattleReportView", function() return CCNode:create() end)

function NewBattleReportView:create(mailInfo, dict, tipParent)
    local view = NewBattleReportView.new()
    Drequire("game.NewBattleReport.NewBattleReportView_ui"):create(view)
    if view:initView(mailInfo, dict, tipParent) then
        return view
    end
end

function NewBattleReportView:initView(mailInfo, dict, tipParent)
    self.m_tipParent = tipParent
    self.m_dragonData = {}
    self.m_lordData = {}
    self.m_heroData = {}
    self.m_heroId = {}
    self.ui.m_nodeRoot:setZOrder(1000)

    self.ui.m_nodeEquipTip:retain()
    self.ui.m_nodeEquipTip:removeFromParent()
    tipParent:addChild(self.ui.m_nodeEquipTip)
    self.ui.m_nodeEquipTip:release()
    self.ui.m_nodePowerTip:retain()
    self.ui.m_nodePowerTip:removeFromParent()
    tipParent:addChild(self.ui.m_nodePowerTip)
    self.ui.m_nodePowerTip:release()

    local MailManager = require("game.Mail.MailManager").getInstance()
    MailManager:setMailInfo(mailInfo)

    local _data = dictToLuaTable(dict)
    local _attUser = dictToLuaTable(mailInfo:getProperty("attUser"))
	local _attReport = arrayToLuaTable(mailInfo:getProperty("attReport"))
	local _defUser = dictToLuaTable(mailInfo:getProperty("defUser"))
	local _defReport = arrayToLuaTable(mailInfo:getProperty("defReport"))
    local _ownerUid
    if mailInfo:getProperty("checkMail") then
        _ownerUid = mailInfo:getProperty("shareUid")
    else
        _ownerUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    end
    local _isAtk = atoi(_data.isatkHelp) > 0 or _attUser.uid == _ownerUid

    self.m_uid = mailInfo:getProperty('uid')
    self.m_control = MailExtraManager:getInstance()

    self.m_layerSummary = MailBattleReportSummaryLayer.create(_data, _isAtk, mailInfo, _attUser, _defUser)
	self:addChild(self.m_layerSummary)

    self.m_layerLord = NewBattleReportLordNode:create(self)
	self:addChild(self.m_layerLord)

    self.m_layerModule = NewBattleReportModuleNode:create(self)
	self:addChild(self.m_layerModule)

    self.m_layerHero = NewBattleReportHeroNode:create(_isAtk, mailInfo, self)
    self:addChild(self.m_layerHero)

    self.m_layerDragon = NewBattleReportDragonNode:create(self, _isAtk, mailInfo)
    self:addChild(self.m_layerDragon)

    self.m_layerAttribute = NewBattleReportAttributeNode:create(self, _data, _isAtk, mailInfo)
    self:addChild(self.m_layerAttribute)

    self:refreshHeight()

    self.m_lordEffectData = require("game.Mail.MailManager").getInstance():getLordEffectData()

    self.m_control:getExtraSnapshotData(self.m_uid, _isAtk, function (data)
        if not data then
            return
        end
        local contents = data.contents
        if not contents then
            return
        end
        local index1 = 1
        local index2 = 2
        -- if not _isAtk then
        --     index1 = 2
        --     index2 = 1
        -- end
        local attacker = contents.attacker
        if not attacker then
            return
        end
        local lord = attacker.lord
        self.m_lordData[index1] = lord
        self.m_layerLord:setEquipList(lord.lordEquip.equipList, index1)
        local hero = attacker.hero
        if hero then
            self.m_heroData[index1] = hero
            for key, value in pairs(hero) do
                self.m_heroId[index1] = key
                if value.heroEquip then
                    self.m_layerHero:setEquipList(value.heroEquip.equipList, index1)
                end
                if value.heroTalisman then
                    self.m_layerHero:setAmulet(value.heroTalisman.item, index1)
                end
            end
        end
        local dragon = attacker.dragon
        if dragon then
            self.m_dragonData[index1] = dragon
            for index, value in ipairs(dragon) do
                if value.dragonBase then
                    self.m_layerDragon:setDragonData(value.dragonBase.itemId, index1, index)
                end
                if value.dragonSpellBook then
                    self.m_layerDragon:setDragonSpellBook(value.dragonSpellBook, index1, index)
                end
            end
        end

        local defender = contents.defender
        if not defender then
            return
        end
        lord = defender.lord
        self.m_lordData[index2] = lord
        self.m_layerLord:setEquipList(lord.lordEquip.equipList, index2)
        local hero = defender.hero
        if hero then
            self.m_heroData[index2] = hero
            for key, value in pairs(hero) do
                self.m_heroId[index2] = key
                if value.heroEquip then
                    self.m_layerHero:setEquipList(value.heroEquip.equipList, index2)
                end
                if value.heroTalisman then
                    self.m_layerHero:setAmulet(value.heroTalisman.item, index2)
                end
            end
        end
        local dragon = defender.dragon
        if dragon then
            self.m_dragonData[index2] = dragon
            for index, value in ipairs(dragon) do
                if value.dragonBase then
                    self.m_layerDragon:setDragonData(value.dragonBase.itemId, index2, index)
                end
                if value.dragonSpellBook then
                    self.m_layerDragon:setDragonSpellBook(value.dragonSpellBook, index2, index)
                end
            end
        end

        self.m_layerModule:setData(self.m_lordData[index1], self.m_lordData[index2], self.m_lordEffectData)

        self.m_layerAttribute:setData(attacker, defender)
    end)
    return true
end

function NewBattleReportView:refresh(offset)
    local height = self.m_height
    self:refreshHeight()
    offset = self.m_height - height
    local _dict = CCDictionary:create()
	_dict:setObject(CCString:create(tostring(offset)), "offset")
	_dict:setObject(CCString:create(tostring(self.m_height)), "height")
    CCSafeNotificationCenter:postNotification("BattleReportMailPopUpView::onChangeStateNewBattleReport", _dict)
    self.m_layerAttribute:resetBtnDetailPosition()
end

function NewBattleReportView:refreshHeight()
    local height = 0
    height = height + self.m_layerSummary:getHeight()
    height = height + self.m_layerLord:getHeight()
    height = height + self.m_layerModule:getHeight()
    height = height + self.m_layerHero:getHeight()
    height = height + self.m_layerDragon:getHeight()
    height = height + self.m_layerAttribute:getHeight()
    self.m_height = height

    local heightPos = 0
    self.m_layerSummary:setPositionY(0)
    heightPos = heightPos - self.m_layerSummary:getHeight()
    self.m_layerLord:setPositionY(heightPos)
    heightPos = heightPos - self.m_layerLord:getHeight()
    self.m_layerModule:setPositionY(heightPos)
    heightPos = heightPos - self.m_layerModule:getHeight()
    self.m_layerHero:setPositionY(heightPos)
    heightPos = heightPos - self.m_layerHero:getHeight()
    self.m_layerDragon:setPositionY(heightPos)
    heightPos = heightPos - self.m_layerDragon:getHeight()
    self.m_layerAttribute:setPositionY(heightPos)
end

function NewBattleReportView:getHeight(  )
    return self.m_height
end

function NewBattleReportView:setDragonSkillList(array)    
    local temp_data = {}
    for _, value in ipairs(array) do
        local skillId = tonumber(value.skillId)
        local level = tonumber(value.level)

        local str = CCCommonUtilsForLua:call("getNameById", value.skillId).." Lv."..tostring(level)
        local descDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", value.skillId, "desc")
        local descNum = DragonController:getDragonSkillDescValue(skillId, level, true, true)
        local skillDesc = DragonController:getDragonSkillDesc(getLang(descDialog), tostring(descNum), skillId)

        table.insert(temp_data, {
            name = CCCommonUtilsForLua:call("getNameById", value.skillId).." Lv."..tostring(level), 
            value = skillDesc
        })
    end
    self:setPowerScrollView(temp_data)
end

function NewBattleReportView:setPowerScrollView(array)
    self.ui.m_powerListNode:removeAllChildren()
    
    local viewSize = self.ui.m_powerListNode:getContentSize()
    local cellHeight = 40
    local viewWidth = viewSize.width
    
    -- 创建 TableView
    local tableView = cc.TableView:create(viewSize)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setAnchorPoint(cc.p(0, 0))
    tableView:setPosition(cc.p(0, 0))
    self.ui.m_powerListNode:addChild(tableView)
    
    -- 保存数据引用
    self.m_powerListData = array
    
    -- cell 尺寸回调
    local function cellSizeForTable(tab, idx)
        return viewWidth, cellHeight
    end
    tableView:registerScriptHandler(cellSizeForTable, cc.TABLECELL_SIZE_FOR_INDEX)
    
    -- cell 创建/复用回调
    local function tableCellAtIndex(tab, idx)
        local cell = tab:dequeueCell()
        if nil == cell then
            cell = cc.TableViewCell:create()
            
            -- 背景（只在创建时初始化）
            local layerBg = cc.LayerColor:create(cc.c4b(0, 0, 0, 115))
            layerBg:setContentSize(cc.size(viewWidth, cellHeight))
            layerBg:setPosition(cc.p(0, 0))
            layerBg:setTag(100)
            cell:addChild(layerBg)
        end
        
        -- 更新数据（Marquee 需要重建）
        local data = array[idx + 1]
        if data then
            local layerBg = cell:getChildByTag(100)
            if layerBg then
                layerBg:setVisible(idx % 2 == 0)  -- 隔行显示
            end
            
            -- 移除旧的 Marquee
            local oldName = cell:getChildByTag(101)
            if oldName then oldName:removeFromParent() end
            local oldValue = cell:getChildByTag(102)
            if oldValue then oldValue:removeFromParent() end
            
            -- 名称标签
            local lblName = cc.Marquee:createFull(data.name or "", {x=0, y=0, width=320, height=20}, 20, 8, cc.MARQUEE_STYLE_LEFT, ccc3(182, 158, 119), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
            lblName:setAnchorPoint(ccp(0, 0.5))
            lblName:setPosition(cc.p(20, cellHeight/2))
            lblName:setTag(101)
            cell:addChild(lblName)
            
            -- 数值标签
            local lblValue = cc.Marquee:createFull(data.value or "", {x=0, y=0, width=320, height=20}, 20, 8, cc.MARQUEE_STYLE_LEFT, ccc3(182, 158, 119), cc.TEXT_ALIGNMENT_RIGHT, "Helvetica")
            lblValue:setAnchorPoint(cc.p(1, 0.5))
            lblValue:setPosition(cc.p(viewWidth - 20, cellHeight/2))
            lblValue:setTag(102)
            cell:addChild(lblValue)
        end
        
        return cell
    end
    tableView:registerScriptHandler(tableCellAtIndex, cc.TABLECELL_SIZE_AT_INDEX)
    
    -- cell 数量回调
    local function numberOfCellsInTableView(tab)
        return #array
    end
    tableView:registerScriptHandler(numberOfCellsInTableView, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    
    tableView:reloadData()
end

function NewBattleReportView:showDragonSkill(index1, index2, posBtn, posNode)
    local data = self.m_dragonData[index1]
    if data then
        local dragonSkill = data[index2].dragonSkill
        if dragonSkill then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 35
            local x = Equip_posX.left
            if index1 == 2 then
                x = Equip_posX.right
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
            self:setDragonSkillList(dragonSkill.skills)
        end
    end
end

function NewBattleReportView:showDragonEffect(index1, index2, posBtn, posNode)
    local data = self.m_dragonData[index1]
    if data and data[index2] and data[index2].dragonBase then
        local effect = data[index2].dragonBase.ef
        if effect then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 55
            local x = Equip_posX.left
            if index1 == 2 then
                x = Equip_posX.right
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
            self:setPowerList(effect)
        end
    end
end

function NewBattleReportView:showDragonDLSEffect(index1, index2, posBtn, posNode)
    local data = self.m_dragonData[index1]
    if data and data[index2] and data[index2].dragonSpellBook then
        local effect = data[index2].dragonSpellBook.ef
        if effect then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 45
            local x = Equip_posX.left
            if index1 == 2 then
                x = Equip_posX.right
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
            self:setPowerList(effect)
        end
    end
end

function NewBattleReportView:showModuleEffect(key, index1, index2, posBtn, posNode)
    local data = self.m_lordData[index1]
    if data and data[key] then
        local effect = data[key].ef
        if effect then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 85
            local x = Equip_posX.left
            if index1 == 2 then
                x = Equip_posX.right
            end
            local show = self:setPowerList(effect)
            if not show then
                return
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
        end
    end
end

function NewBattleReportView:showHeroEffect(index1, posBtn, posNode)
    if not self.m_heroId[index1] or not self.m_heroData[index1] then
        return
    end
    local data = self.m_heroData[index1]
    data = data[self.m_heroId[index1]]
    if data and data.heroBase then
        local effect = data.heroBase.ef
        if effect then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 55
            local x = Equip_posX.left
            local width = 0
            if index1 == 2 then
                width = cc.Director:getInstance():getWinSize().width
                x = Equip_posX.right
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(width + posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
            self:setPowerList(effect)
        end
    end
end

function NewBattleReportView:showAmuletEffect(index1, posBtn, posNode)
    if not self.m_heroId[index1] or not self.m_heroData[index1] then
        return
    end
    local data = self.m_heroData[index1]
    data = data[self.m_heroId[index1]]
    if data and data.heroTalisman then
        local effect = data.heroTalisman.ef
        if effect then
            posNode = self.ui.m_nodePowerTip:getParent():convertToNodeSpace(posNode)
            posNode.y = posNode.y + 45
            local x = Equip_posX.left
            local width = 0
            if index1 == 2 then
                width = cc.Director:getInstance():getWinSize().width
                x = Equip_posX.right
            end
            self.ui.m_nodePowerTip:setPosition(cc.p(x, posNode.y))
            self.ui.m_spPower:setPositionX(width + posBtn.x - x)
            self.ui.m_nodePowerTip:setVisible(true)
            self:setPowerList(effect)
        end
    end
end

function NewBattleReportView:setEquipEffectList(data)
    self.ui.m_nodeCurrentEquipIcon:removeAllChildren()
    local node = NewBattleReportEquipment:create(data, nil, true)
    self.ui.m_nodeCurrentEquipIcon:addChild(node)
    self.ui.m_nodeCurrentEquipName:setString(node.m_nameStr)
    self.ui.m_nodeCurrentEquipLv:setString(node.m_lvStr)

    local layer = cc.Layer:create()
    layer:setAnchorPoint(cc.p(0,0))

    self.ui.m_equipEffectListNode:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_equipEffectListNode:getContentSize())
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    scrollView:ignoreAnchorPointForPosition(false)
    scrollView:setAnchorPoint(ccp(0, 0))
    scrollView:setPosition(cc.p(0, 0)) 
    self.ui.m_equipEffectListNode:addChild(scrollView)
    scrollView:addChild(layer)

    local cellHeight = 40
    local height = 0
    
    local t = node.m_effectMap
    local index = 1
    for i = #t, 1, -1 do
        local value = t[i]
        local layerBg = CCLoadSprite:call("createScale9Sprite", "Common666_BG_xingxi-toumingdu45%.png")
        layerBg:setAnchorPoint(cc.p(0, 0))
        layerBg:setOpacity(115)
        layerBg:ignoreAnchorPointForPosition(false)
        layerBg:setPreferredSize(cc.size(self.ui.m_equipEffectListNode:getContentSize().width, cellHeight))
        layerBg:setPosition(cc.p(0, height))
        layerBg:setVisible(index % 2 ~= 0)
        layer:addChild(layerBg)

        local str = value.name
        local color = ccc3(182, 158, 119)
        if value.color then
            color = value.color
        end
        local lblText = cc.Marquee:createFull(str, {x=0, y=0, width=320, height=20}, 20, 8, cc.MARQUEE_STYLE_LEFT, color, cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        lblText:setAnchorPoint(ccp(0, 0.5))
        lblText:setPosition(cc.p(40, height + cellHeight/2))
        layer:addChild(lblText)

        if value.gemIcon then
            local icon = CCLoadSprite:createSprite(string.format("%s.png", value.gemIcon))
            CCCommonUtilsForLua:call('setSpriteMaxSize', icon, 35)
            icon:setPosition(20, height + cellHeight/2)
            layer:addChild(icon)
        end

        local lblValue = cc.LabelTTF:create()
        lblValue:setFontSize(20)
        lblValue:setColor(cc.c3b(182, 158, 119))
        if value.color then
            lblValue:setColor(value.color)
        end
        lblValue:setAnchorPoint(cc.p(1, 0.5))
        lblValue:setPosition(cc.p(self.ui.m_powerListNode:getContentSize().width - 20, height + cellHeight/2))
        lblValue:setString(value.value)
        layer:addChild(lblValue)

        height = height + cellHeight
        index = index + 1
    end
    scrollView:setContentSize(cc.size(self.ui.m_equipEffectListNode:getContentSize().width, height))
    scrollView:setContentOffset(cc.p(0, self.ui.m_equipEffectListNode:getContentSize().height - height))
end

function NewBattleReportView:showEquipEffect(type, data, pos, index1, index2)
    self:setEquipEffectList(data)

    if index2 == 0 then
        index2 = 3
    end
    for i=1,2 do
        for j=1,3 do
            self.ui["m_spPos" .. i .. "_" .. j]:setVisible(false)
        end
    end
    pos = self.ui.m_nodeEquipTip:getParent():convertToNodeSpace(pos)
    pos.y = pos.y + 35
    local x = Equip_posX.left
    if index1 == 2 then
        x = Equip_posX.right
    end
    self.ui.m_nodeEquipTip:setVisible(true)
    self.ui.m_nodeEquipTip:setPosition(cc.p(x, pos.y))
    self.ui["m_spPos" .. index1 .. "_" .. index2]:setVisible(true)
end

function NewBattleReportView:setPowerList(array)
    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
    local temp_data = {}
    -- for key, value in pairs(array) do
    --     if tonumber(value) ~= 0 then
    --         local temp = DataController.LuaEffectController:getEffectFormatConfigIncludedEffect(key)
    --         local str = ""
    --         if temp then
    --             str = getLang(temp.desc)
    --         end
    --         local str2 = DataController.LuaEffectController:getEffectFormatStr(key, value)
    --         table.insert(temp_data, {
    --             name = str, 
    --             value = str2
    --         })
    --     end
    -- end

    array = self:setDataByTable(array)
    local temp_data = {}
    for key, value in pairs(array) do
        if tonumber(value.value) ~= 0 then
            local str = getLang(value.config.name)
            local str2 = DataController.LuaEffectController:getEffectFormatStr(value.effect_key, value.value)
            table.insert(temp_data, {
                name = str, 
                value = str2
            })
        end
    end

    if #temp_data == 0 then
        return false
    end
    
    self:setPowerScrollView(temp_data)
    return true
end

function NewBattleReportView:onClickCloseEquipTip()
    self.ui.m_nodeEquipTip:setVisible(false)
end

function NewBattleReportView:onClickClosePowerTip()
    self.ui.m_nodePowerTip:setVisible(false)
end

function NewBattleReportView:setDataByTable(array)
    self:initEffectMapConfig()
    local temp_data = {}
    for key, value in pairs(self.m_effectMap) do
        local num = 0
        local effect_key = ""
        for _,vv in ipairs(value.effect) do
            local d = array[vv[1]]
            if d then
                effect_key = vv[1]
                num = num + d
            end
        end
        if num > 0 then
            table.insert(temp_data, {
                config = value,
                value = num,
                effect_key = effect_key,
            })
        end
    end
    return temp_data
end

function NewBattleReportView:initEffectMapConfig()
    if self.m_effectMap then
        return
    end
    local effectMap = GeneralManager:call("getInstance"):getProperty("GeneralAttMap")
	self.m_effectMap = {}
	for k,v in pairs(effectMap or {}) do
        local temp = {}
        local effectStr = v:getProperty("effect")
        local effect = string.split(effectStr, "|")
        temp.effect = {}
        for _,vv in ipairs(effect) do
            local list = string.split(vv, ";")
            table.insert(temp.effect, list)
        end
        temp.name = v:getProperty("name")
        temp.mail_order = v:getProperty("mail_order")
        temp.type = v:getProperty("show")
        temp.mark = v:getProperty("buff")
        table.insert(self.m_effectMap, temp)
	end
	table.sort(self.m_effectMap, function(a, b)
		return a.mail_order < b.mail_order
	end)
end

return NewBattleReportView