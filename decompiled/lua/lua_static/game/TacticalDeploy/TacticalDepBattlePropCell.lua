local TacticalDepBattlePropCell = class("TacticalDepBattlePropCell",function ( )
    return CCTableViewCell:new()
end)

function TacticalDepBattlePropCell:create()
    local cell = TacticalDepBattlePropCell.new()
    Drequire("game.TacticalDeploy.TacticalDepBattlePropCell_ui"):create(cell)
    if cell:init() then
        return cell
    end
end

function TacticalDepBattlePropCell:init()
    self.ui.m_btn:setVisible(false)
    self.ui.m_descSpr:setVisible(false)  
    return true
end

--type:1 阵法球界面用
--     2 主界面,出征界面用
--     3 单个阵法球详细属性
function TacticalDepBattlePropCell:refreshCell(info, idx)
    ------------------init------------------
    self.ui.m_name:setString("")
    self.ui.m_value:setString("")
    self.ui.m_btn:setVisible(false)
    self.ui.m_cellBG1:setVisible(false)
    self.ui.m_cellBG2:setVisible(false)    
    self.ui.m_cellBG3:setVisible(false)
    ------------------init------------------

    local data = info.data
    self.name = data.arms_name or ""
    self.effect_name = info.effect_name or ""
    self.description = info.desc or ""
    self.effect_value = info.effect_value or ""
    self.ui.m_name:setScale(1)
    --title: 0 非title  1:阵法球title  2:等级title
    self.titleType = info.title or 0
    if self.titleType == 0 then
        self.ui.m_cellBG2:setVisible(true)     
        self.ui.m_name:setString(getLang(self.effect_name))
        self.ui.m_value:setString(self.effect_value.."%")
        if self.description ~= "" then
            self.ui.m_btn:setVisible(true)
            self.ui.m_descSpr:setVisible(true)
        end
    else     
        self.ui.m_cellBG1:setVisible(true)
        if self.titleType == 1 then            
            self.ui.m_name:setString(getLang(self.name))
        else            
            local level = data.level
            self.ui.m_name:setString("Lv."..level)
        end
        self.ui.m_name:setScale(1.2)        
    end

    self.color = tonumber(info.color) or 1
    local type = info.type or 0

    if type == 1 then     
        self.ui.m_name:setPositionX(70)
        self.ui.m_btn:setPositionX(self.ui.m_name:getContentSize().width + 95)     
    elseif type == 2 or type == 3 then              
        self.ui.m_btn:setPositionX(self.ui.m_name:getContentSize().width + 75)
        self.ui.m_name:setColor(getRGBByQuality(self.color))
    end
    
    if type == 3 then
        -- self.ui.m_btn:setVisible(false)
        self.ui.m_name:setColor(getRGBByQuality(self.color))
    end
end

function TacticalDepBattlePropCell:onClickInfo()
    local info = {name=self.name,effect_name = self.effect_name,description = self.description,effect_value = self.effect_value}
    local view = Drequire("game.TacticalDeploy.TacticalDepPropInfoView"):create(info)
    PopupViewController:addPopupView(view)
end

return TacticalDepBattlePropCell