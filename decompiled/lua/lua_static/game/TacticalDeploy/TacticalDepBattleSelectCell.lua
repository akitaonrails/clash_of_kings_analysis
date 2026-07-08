local TacticalDepBattleSelectCell = class("TacticalDepBattleSelectCell",function ( )
    return CCTableViewCell:create()
end)

function TacticalDepBattleSelectCell:create()
    local cell = TacticalDepBattleSelectCell.new()
    Drequire("game.TacticalDeploy.TacticalDepBattleSelectCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function TacticalDepBattleSelectCell:init()
    self:initCellNode(0)
    return true
end

function TacticalDepBattleSelectCell:initCellNode(num)
    for i=1,4 do
        local node = self.ui.m_rootNode:getChildByTag(i)
        node:setVisible(false) 
    end
    for i=1,num do        
        local node = self.ui.m_rootNode:getChildByTag(i)
        node:setVisible(true)
        local name = self.info[i].name        
        self.ui["m_nameLabel"..i]:setString(getLang(name))
    end
end

function TacticalDepBattleSelectCell:refreshCell(info, idx)
    -- dump(info,"hxq info is ")
    self.index = -1
    self.info = info.data
    self.parent = info.parent
    self.openType = self.parent.openType
    self.type = self.parent.m_type --1/选择守护阵法界面 0/出征选择
    local size = #self.info
    self:initCellNode(size)
    self.selectIndex = -1
    for index = 1,size do
        self:setCellNode(index)
    end
    self:setCellState()
end

function TacticalDepBattleSelectCell:setCellNode(index)
    local id = self.info[index].id
    if id ~= self.parent.selectID then
        self.ui["m_selectSpr"..index]:setVisible(false)
    else
        self.selectIndex = index
        self.ui["m_selectSpr"..index]:setVisible(true)
    end    
end

function TacticalDepBattleSelectCell:setCellState()
    local state_label = {
        [1] = "165135",--未解锁
        [2] = "",--正常状态 
        [3] = "9700224",--守城使用中 
        [4] = "9700225",--出征中          
    }
    for index=1, #self.info do
        local state = self.info[index].state or -1
        local spr =  self.ui["m_sprNode"..index]:getChildByTag(1) 
        if state ~= 0 then
            local label = state_label[state+2]
            if label ~= "" then
                self.ui["m_stateLabel"..index]:setString(getLang(label))
            end
        end
        --未解锁
        if state == -1 then
            CCCommonUtilsForLua:call("setSpriteGray", spr, true)
        end

        --出征界面        
        if self.type == 0 then
            if self.openType == 2 and self.info[index].deadMarch then
                CCCommonUtilsForLua:call("setSpriteGray", spr, false)
            else
                CCCommonUtilsForLua:call("setSpriteGray", spr, state ~= 0)
            end
        end

        --编队界面,只有未解锁置灰
        if self.openType == 1 then
            if state == -1 then
                CCCommonUtilsForLua:call("setSpriteGray", spr, true)
            else
                CCCommonUtilsForLua:call("setSpriteGray", spr, false)
                self.ui["m_stateLabel"..index]:setVisible(false)
            end
        end
    end
end

function TacticalDepBattleSelectCell:onClickSpr1( )
	self:setSelectIndex(1)
end

function TacticalDepBattleSelectCell:onClickSpr2( )
	self:setSelectIndex(2)
end

function TacticalDepBattleSelectCell:onClickSpr3( )
	self:setSelectIndex(3)
end

function TacticalDepBattleSelectCell:onClickSpr4( )
	self:setSelectIndex(4)
end

function TacticalDepBattleSelectCell:setSelectIndex( index )

    local state = tonumber(self.info[index].state) or -1
    -- dump(state,"hxq state is ")
    if state == -1 then
        CCCommonUtilsForLua:call("flyHint","","",getLang("165135"))--未解锁       
        return
    elseif state == 1 and self.parent.m_type == 0 and self.openType ~= 1 then
        CCCommonUtilsForLua:call("flyHint","","",getLang("9700221"))--守城中
        return
    elseif state == 2 and self.openType == 2 and (not self.info[index].deadMarch) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700225"))--9700225=出征中
        return
    elseif state == 2 and self.openType ~= 1 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700225"))
        return
    end

    for i=1,4 do
        self.ui["m_selectSpr"..i]:setVisible(false)
    end
    if self.selectIndex ~= index then
        self.ui["m_selectSpr"..index]:setVisible(true)
        self.selectIndex = index
    else
        self.ui["m_selectSpr"..index]:setVisible(false)
        self.selectIndex = -1
    end

    if self.selectIndex ~= -1 then
        local id = self.info[self.selectIndex].id
        self.parent.selectID = id
    else
        self.parent.selectID = ""
    end
    self.parent:setPropInfo()
end

return TacticalDepBattleSelectCell