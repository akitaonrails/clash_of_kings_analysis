-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 属性信息查看页cell
local nodeBgTbl = {
    [0] = "ForeignCiviTechHolyLand_technology.png",
    [1] = "ForeignCiviTech_technology.png",
    [2] = "ForeignCiviTechAtlantis_technology.png",
    [3] = "aida_technology.png",
    [4] = "ForeignCiviTechHolyLand_technology.png",
}
local tbl = {
    [0] = {"ForeignCiviTechHolyLand_biaotikuang", ccc3(236,222,170)},
    [1] = {"ForeignCiviTech_technology", ccc3(179,207,254)},
    [2] = {"ForeignCiviTech_technology", cc.c3b(179,207,254)},
    [3] = {"aida_biaotikuang", ccc3(236,222,170)},
    [4] = {"ForeignCiviTechHolyLand_biaotikuang", ccc3(236,222,170)},
}

local ForeignCiviTechMoreInfoCell = class("ForeignCiviTechMoreInfoCell", cc.TableViewCell)
function ForeignCiviTechMoreInfoCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechMoreInfoCell.ccbi",0,nil,true)
end

function ForeignCiviTechMoreInfoCell:refreshCell( info, idx )
    self.m_info = info
    self.m_idx = idx
    self.ui.m_titleLabel:setString('')
    self.ui.m_levelLabel:setString('')
    self.ui.m_valueLabel:setString('')
    self.ui.m_powerLabel:setString('')
    self.ui.m_bg:setVisible(math.mod(idx,2) == 0)
    if info.tittle == 1 then
        self.ui.m_titleLabel:setString(info.nameTxt .. ' ' .. getLang('102191'))
    elseif info.tittle == 2 then
        self.ui.m_levelLabel:setString(getLang('5600244'))
        -- self.ui.m_valueLabel:setString(info.desTxt)
        -- 52247313=属性值
        self.ui.m_valueLabel:setString(getLang('52247313'))
        self.ui.m_powerLabel:setString(getLang('151439'))
    else
        local scienceId = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", info.id, "science_id")
        local data = ForeignCiviTechController:getScienceDataById(scienceId)
        if table.isNilOrEmpty(data) then
            return
        end
        local lv = CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", info.id, "science_lv")
        self.ui.m_levelLabel:setString(lv)
        self.ui.m_powerLabel:setString(CC_CMDITOA(CCCommonUtilsForLua:getPropByIdGroup("foreign_civilization_up", info.id, "power")))
        local valueStr = data:getBuffParaStrByLevel(atoi(lv))
        self.ui.m_valueLabel:setString(valueStr)

        local civiType = data:getCiviType()
        local pic = nodeBgTbl[tonumber(civiType)]
        utils.resetSpriteFrame(self.ui.m_bg, pic, 'ForeignCiviTech_technology.png')
        
        self.ui.m_bg:setPreferredSize(cc.size(580, 38))
        
        local color = tbl[tonumber(civiType)][2]
        self:setLabelColor(color)
    end
   
    if info.type then
        utils.resetSpriteFrame(self.ui.m_bg, tbl[info.type][1]..".png", 'ForeignCiviTech_technology.png')
        self.ui.m_bg:setPreferredSize(cc.size(580, 38))
        local color = tbl[tonumber(info.type)][2]
        self:setLabelColor(color)
    end
    
end

function ForeignCiviTechMoreInfoCell:setLabelColor(color)
    self.ui.m_levelLabel:setColor(color)
    self.ui.m_titleLabel:setColor(color)
    self.ui.m_valueLabel:setColor(color)
    self.ui.m_powerLabel:setColor(color)
end

function ForeignCiviTechMoreInfoCell:getColor()
    if self.m_info.type == 3 then
        return 
    else
        return 
    end
end

return ForeignCiviTechMoreInfoCell