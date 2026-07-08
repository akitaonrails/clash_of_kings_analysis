NewSuitListView2 = class("NewSuitListView2", function() return PopupBaseView:call("create") end)
NewSuitListView2.__index = NewSuitListView2

-- 0 = 武器
-- 1 = 头盔
-- 2 = 衣服（万能装备）
-- 3 = 裤子
-- 4 = 鞋子
-- 5 = 戒指
-- 6 = 套装（龙晶）
suitPageState = 
{
    SuitPageNomal = 0, -- 锻造
    SuitPageReForm = 1, -- 改造
    SuitPageStone = 2, -- 黑曜石
}

local equipLabelHeight = 22
local equipCellHeight = 250
local equipCellWidth = 640
local suitLabelWidth = 75
local suitLabelHeight = 40
local addCellMax = 7

function NewSuitListView2:create(data)
    local ret = NewSuitListView2.new()
    Drequire("game.equipment.NewEquip.NewSuitListView2_ui"):create(ret, 1)
    if ret:initView(data) == false then
        return nil
    end
    return ret
end

function NewSuitListView2:initView(data)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    --UI
    self.ui.m_titleLabel:setString(getLang("161026"))

    self.m_data = data
    if self.m_data then
        local reform = tonumber(self.m_data.reform or 0)
        self.m_reform = reform
        local suitIcon = CCLoadSprite:call("createSprite", self.m_data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_EQUIP)
        if suitIcon then
            self.ui.m_iconNode:addChild(suitIcon)
            CCCommonUtilsForLua:call("setSpriteMaxSize", suitIcon, 100, true)
        end
        --title
        self.ui.m_nameLabel:setString(getLang(self.m_data.group_name))
        self.ui.m_typeLabel:setString(getLang(self.m_data.group_type))
        self.ui.m_lvLabel:setString(getLang("102272" , self.m_data.equipLevel))
        self.ui.m_desLabel:setString(getLang(self.m_data.suit_desc))
        --content
        --color
        self.m_colorData = {}
        table.insert(self.m_colorData , colorState.ColorWhite)
        table.insert(self.m_colorData , colorState.ColorGreen)
        table.insert(self.m_colorData , colorState.ColorBlue)
        table.insert(self.m_colorData , colorState.ColorPurple)
        table.insert(self.m_colorData , colorState.ColorRed)
        table.insert(self.m_colorData , colorState.ColorGold)
        if reform == 2 then
            -- 特殊装备改造
            self.m_colorData = {colorState.ColorGold}
        end
        self.ui:setTableViewDataSource("m_colorTableView", self.m_colorData)
        self.ui.m_colorTableView:setTouchEnabled(false)
        
        --cellData
        self.m_suitGroup = tonumber(self.m_data.suit_group)
        self.m_suitColor = colorState.ColorGold
        self:refreshTableView(self.m_suitGroup , self.m_suitColor)
    end
    return true;
end

function NewSuitListView2:refreshTableView( suitGroup , equipColor  )
    self.m_equipListData = {}
    self.m_data = {}
    self.ui.m_effNumLabelGold1:setString("")
    self.ui.m_effNumLabelGold2:setString("")
    self.ui.m_effNumLabelGold3:setString("")
    self:setParticle()
    local suitData = EquipmentController.m_suitData or {}
    for k,v in pairs(suitData) do
        if v.suit_group and tonumber(v.suit_group) == tonumber(suitGroup) and v.id and v.suit_color and tonumber(v.suit_color) == tonumber(equipColor) - 1 then
            self.m_data = v
            local suitId = tonumber(v.id)
            local equipData = EquipmentController.m_equipData or {}
            for b,d in pairs(equipData) do
                if d.suit_id and tonumber(d.suit_id) == suitId and self.m_reform==tonumber(d.reform or 0) then
                    d.node = self.ui.node_content
                    table.insert(self.m_equipListData , d)
                end
            end
        end
    end
    if self.m_equipListData and #self.m_equipListData > 0 then
        local function sortBySite(a,b)
            return tonumber(a.site) < tonumber(b.site)
        end
        table.sort(self.m_equipListData , sortBySite)
    end
    self:createLabelNum(self.m_equipListData)
    -- dump(self.m_equipListData,"self.m_equipListData~~~~~(()()()")
    self.ui:setTableViewDataSource("m_listTableView", self.m_equipListData)

    --effect Num
    --[[
    if self.m_data and self.m_data.suit_num1 and self.m_data.suit_para1 then
        self.ui.m_effectLabel1:setString(getLang("190002") .. "(2)" .. ":")
        self.ui.m_effectLabel2:setString(getLang("190002") .. "(4)" .. ":")
        self.ui.m_effectLabel3:setString(getLang("190002") .. "(6)" .. ":")
        self.ui.m_effNumLabelOrange1:setString(getLang(self.m_data.suit_show1))
        self.ui.m_effNumLabelOrange2:setString(getLang(self.m_data.suit_show2))
        self.ui.m_effNumLabelOrange3:setString(getLang(self.m_data.suit_show3))

        if equipColor == 1 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(199, 190, 179))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(199, 190, 179))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(199, 190, 179))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(199, 190, 179))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(199, 190, 179))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(199, 190, 179))
        end
        if equipColor == 2 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(86, 229, 120))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(86, 229, 120))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(86, 229, 120))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(86, 229, 120))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(86, 229, 120))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(86, 229, 120))
        end
        if equipColor == 3 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(69, 153, 248))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(69, 153, 248))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(69, 153, 248))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(69, 153, 248))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(69, 153, 248))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(69, 153, 248))
        end
        if equipColor == 4 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(175, 73, 234))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(175, 73, 234))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(175, 73, 234))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(175, 73, 234))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(175, 73, 234))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(175, 73, 234))
        end
        if equipColor == 5 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(232, 119, 31))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(232, 119, 31))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(232, 119, 31))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(232, 119, 31))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(232, 119, 31))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(232, 119, 31))
        end
        if equipColor == 6 then 
            self.ui.m_effNumLabelOrange1:setColor(cc.c3b(255, 182, 0))
            self.ui.m_effNumLabelOrange2:setColor(cc.c3b(255, 182, 0))
            self.ui.m_effNumLabelOrange3:setColor(cc.c3b(255, 182, 0))
            self.ui.m_effNumLabelGold1:setColor(cc.c3b(255, 182, 0))
            self.ui.m_effNumLabelGold2:setColor(cc.c3b(255, 182, 0))
            self.ui.m_effNumLabelGold3:setColor(cc.c3b(255, 182, 0))
        end

        local para = string.split(self.m_data.suit_para1 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(self.m_data.suit_num1))) .. format2

            self.ui.m_effNumLabelGold1:setString(effectNum)
        end
        para = string.split(self.m_data.suit_para2 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(self.m_data.suit_num2))) .. format2
            self.ui.m_effNumLabelGold2:setString(effectNum)
        end
        para = string.split(self.m_data.suit_para3 , "|")
        if para and para[1] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(para[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(para[1]))
            local effectNum = format1 .. string.format("%.2f", tostring(tonumber(self.m_data.suit_num3))) .. format2
            self.ui.m_effNumLabelGold3:setString(effectNum)
        end
    end
    ]]
    -- 新的套装条数是可配的，兼容旧的
    if self.m_data then
        local prosData = self:parseProsData(equipColor)
        self.ui.m_prosTableView:setVisible(true)
        self.ui:setTableViewDataSource("m_prosTableView", prosData)
    end
end

function NewSuitListView2:parseProsData(equipColor)
    -- 解析属性数据
    local res = {}
    if self.m_data.suit_num and self.m_data.suit_para then
        local suit_num = string.split(self.m_data.suit_num, ';')
        local suit_para = string.split(self.m_data.suit_para, ';')
        local suit_show = string.split(self.m_data.suit_show, ';')
        for i = 1, #suit_num do
            local numInfo = string.split(suit_num[i], '#')
            local paraInfo = string.split(suit_para[i], '#')
            local showInfo = string.split(suit_show[i], '#')
            local data = {value = numInfo[1], num = numInfo[2], para = paraInfo[2], show = showInfo[2]}
            data.equipColor = equipColor
            table.insert(res, data)
        end
    elseif self.m_data.suit_num1 and self.m_data.suit_para1 then
        --这里有个非常牛逼的特殊处理，任何修改这部分的人都要小心
        --如果配置表里面 没有 suit_num1 和 suit_para1 字段，那么在铁匠铺-》套装-》特殊改造中，
        --新增加的套装，就会出现数据刷新问题，反复切换tab就能看到不正常了。
        --但是 suit_num1 和 suit_para1 字段，你不一定用得上，
        --为了保证显示正常，同时又能有一些自定义的功能，在弑神套装中，两个参数为0
        --如果你想加其他的特殊处理，可以再定义其他的默认值，或者将这块糟糕的逻辑重新改写
        if self.m_data.suit_num1=="0" and self.m_data.suit_para1=="0" then 
            for i=1,6 do
                table.insert(res, {show = '52045628', value = i, equipColor = equipColor})
            end
        else
            for i = 1, 3 do
                if self.m_data['suit_num'..i] then
                    local data = {value = i*2, num = self.m_data['suit_num'..i], para = self.m_data['suit_para'..i], show = self.m_data['suit_show'..i]}
                    data.equipColor = equipColor
                    table.insert(res, data)
                end
            end
        end
    else
        --特殊装备改造 中,有的套装无任何默认继承的套装，所以显示默认的文本
        --策划需求：此情况下，显示6个装套集成属性描述文本
        for i=1,6 do
            table.insert(res, {show = '52045628', value = i, equipColor = equipColor})
        end
    end
    return res
end

function NewSuitListView2:onTouchBegan(x, y)
    return true
end
function NewSuitListView2:onTouchEnded(x, y)
end

function NewSuitListView2:getClickedColorBack( obj )
    local intObj = tolua.cast(obj, "CCInteger")
    if (obj and intObj) then
        -- self.m_openItemId = intObj:getValue()
        self.m_suitColor = intObj:getValue()
        self:refreshTableView(self.m_suitGroup , self.m_suitColor)
    end
end

function NewSuitListView2:setParticle()
    local color = self.m_suitColor % 10 
    local addStr = ""
    local parColor = cc.c4f(0, 0, 0, 0)
    if color == 1 then 
        self.ui.m_particleNode:setPositionX(193.0)
        parColor = cc.c4f(0, 0, 0, 0)
    elseif color == 2 then 
        self.ui.m_particleNode:setPositionX(269.0)
        parColor = cc.c4f(0, 0, 0, 0)
    elseif color == 3 then 
        self.ui.m_particleNode:setPositionX(345.0)
        parColor = cc.c4f(0, 0, 0, 0)
    elseif color == 4 then 
        self.ui.m_particleNode:setPositionX(419.0)
        parColor = cc.c4f(0, 0, 0, 0)
    elseif color == 5 then 
        self.ui.m_particleNode:setPositionX(495.0)
        parColor = cc.c4f(0, 0, 0, 0)
    elseif color == 6 then 
        self.ui.m_particleNode:setPositionX(568.0)
        parColor = cc.c4f(0.0, 0.0, 0.0, 0)
    end
    self.ui.m_particleUpNode:removeAllChildren()
    self.ui.m_particleDownNode:removeAllChildren()
    self.ui.m_particleLeftNode:removeAllChildren()
    self.ui.m_particleRightNode:removeAllChildren()
    local par1 = ParticleController:call("createParticle",   "baizhuangbei_xi")
    if par1 then 
        par1:setStartColor(parColor)
        self.ui.m_particleUpNode:addChild(par1)
    end
    local par2 = ParticleController:call("createParticle",  "baizhuangbei_dong")
    if par2 then 
        par2:setStartColor(parColor)
        self.ui.m_particleDownNode:addChild(par2)
    end
    local par3 = ParticleController:call("createParticle",  "baizhuangbei_nan")
    if par3 then 
        par3:setStartColor(parColor)
        self.ui.m_particleLeftNode:addChild(par3)
    end
    local par4 = ParticleController:call("createParticle",  "baizhuangbei_bei")
    if par4 then 
        par4:setStartColor(parColor)
        self.ui.m_particleRightNode:addChild(par4)
    end

end

function NewSuitListView2:onEnter()
    registerScriptObserver(self, self.getClickedColorBack, "NEWEQUIP_COLOR_CLICKED")
    UIComponent:call("showPopupView", 1)
    self.ui.m_listTableView:setTouchEnabled(true)
end

function NewSuitListView2:onExit()
    unregisterScriptObserver(self, "NEWEQUIP_COLOR_CLICKED")
    self.ui.m_listTableView:setTouchEnabled(false)
end

function NewSuitListView2:onHelpBtnClick(  )
    LuaController:call("showFAQ","45246")
end

function NewSuitListView2:createLabelNum( data )
    for k,v in pairs(data) do
        local labelNum = 0
        if v.show1 then
            labelNum = labelNum + 1
        end
        if v.show2 then
            labelNum = labelNum + 1
        end
        if v.show3 then
            labelNum = labelNum + 1
        end
        if v.show4 then
            labelNum = labelNum + 1
        end
        if v.show5 then
            labelNum = labelNum + 1
        end
        if v.show6 then
            labelNum = labelNum + 1
        end
        if v.show3 then
            labelNum = labelNum + 1
        end
        if v.ran_num then
            labelNum = labelNum + tonumber(v.ran_num)
        end
        v.labelNum = labelNum
    end
end

function NewSuitListView2:cellSizeForTable(tab, idx)
    if tab == self.ui.m_listTableView then
        if self.m_equipListData and self.m_equipListData[idx + 1] then
            local addCellNum = tonumber(self.m_equipListData[idx + 1].labelNum)
            if addCellNum > addCellMax then
                local tempHight = equipCellHeight + equipLabelHeight * (addCellNum - addCellMax)
                return equipCellWidth , tempHight
            end
            return equipCellWidth ,equipCellHeight
        end
        return equipCellWidth ,equipCellHeight
    elseif tab == self.ui.m_prosTableView then
        return 575, 30
    end
    return suitLabelWidth , suitLabelHeight
end

return NewSuitListView2