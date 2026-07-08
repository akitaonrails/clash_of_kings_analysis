-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 主页面cell

local ForeignCiviTechCell = class("ForeignCiviTechCell", cc.TableViewCell)

function ForeignCiviTechCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechCell.ccbi",0,nil,true,
    {'onClickSwtich'})
    self.ui.m_btnSwitch:setSwallowsTouches(false)
    self:initPar()
end

function ForeignCiviTechCell:initPar()
    local parTbl = {"all_glow","all_smoke"}
    for i=1,#parTbl do
        local par = ParticleController:call("createParticle", parTbl[i])
        if par then
            par:setScale(0.65)
            self.ui.m_parNode:addChild(par)
            self.ui.m_parNode:setVisible(false)
        end
    end
end

function ForeignCiviTechCell:refreshCell( info, idx )
    self.m_info = info
    self.m_idx = idx
    if table.isNilOrEmpty(info) then
        self.ui.m_civiName:setString(getLang('190374'))
        local sp = CCLoadSprite:call("getSF", 'ForeignCiviTech_otherType.png')
        if sp then
            self.ui.m_civiSpr:setSpriteFrame(sp)
        end
    else
        local name = ForeignCiviTechController:getCiviNameByCiviType(info.civiType)
        self.ui.m_civiName:setString(getLang(name))
        -- local picName = table.concat({'ForeignCiviTech_CiviType',info.civiType, '.png'})
        local picName = ForeignCiviTechController:getCiviIconByCiviType(info.civiType)
        local sf = utils.getSafeSpriteFrame(picName,'ForeignCiviTech_otherType.png')
        if sf then
            self.ui.m_civiSpr:setSpriteFrame(sf)
        end

        if info.civiType == '2' then
            self.ui.m_txtBg:setScaleX(0.55)
        end
    end
    self:onSelected()
end

function ForeignCiviTechCell:onSelected()
    local civiType = self.m_idx+1
    local parView = self.m_info.parView
    if parView and parView.m_curSelectType then
        self.ui.m_parNode:setVisible(civiType == parView.m_curSelectType)
    end
    if not self.m_info or table.isNilOrEmpty(self.m_info) then
        self.ui.m_parNode:setVisible(false)
    end
end

function ForeignCiviTechCell:onClickSwtich()
    if table.isNilOrEmpty(self.m_info) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("103073")) -- 敬请期待
        return
    end
    local parView = self.m_info.parView
    if parView and parView.setSwtich then
        parView:setSwtich(self.m_idx+1)
    end
end

return ForeignCiviTechCell