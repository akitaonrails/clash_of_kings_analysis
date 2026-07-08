--pve角色复活
local PVEOtherRoleView = class("PVEOtherRoleView",
    function ( )
        return PopupBaseView:create()
    end)

PVEOtherRoleView.__index = PVEOtherRoleView


local HP_BAR_WIDTH = 250

function PVEOtherRoleView:create(data)
    local view = PVEOtherRoleView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEOtherRoleView.ccbi",0,nil,true,{})
    if view:initView(data) then
        return view
    end
end

function PVEOtherRoleView:initView(data)
    registerNodeEventHandler(self)
    self:registerTouchFuncs()
    tolua.cast(self.ui.m_clipRed, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipBlue, "cc.ClippingRectangleNode")
    self.uid = data.uid
    self.pointId = data.pointId
  
    PVEDataCtl:reqOtherInfo(self.pointId)
    return true
end
function PVEOtherRoleView:updateView(data)
   
     --兵种图标
    local picSpr = PVEDataCtl:getArmyTagIconById(data.armyId or "")
    local sf1 = utils.getSafeSpriteFrame(picSpr, "blankFrame.png")
    self.ui.m_sprArmy:setSpriteFrame(sf1)
    self.ui.m_sprArmy:setScale(30 / self.ui.m_sprArmy:getContentSize().width)

    --头像
    local info_pic = data.pic
    local info_picVer = data.picVer
    local info_uid = self.uid
    local info_picfraId = data.picfraId or ""
    local name = data.name
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, "", info_picVer, 70)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    self.ui.m_lbName:setString(name)
    self.ui.m_lbHP:setString("HP")
    self.ui.m_lbEXP:setString("EXP")
    --hp
    self:setHPBar(atoi(data.otherCurToops), atoi(data.otherHurtToops), PVEDataCtl:getMaxToops())
    --EXP
    self:setExp(data)
    local instance = PVEMapController:call("getInstance")
    local pos = instance:call("getTilePtByIndex", self.pointId)
    self.ui.m_lbPos:setString(string.format("(%d,%d)",pos.x,pos.y))
    self:addEquip(data.equip)
    self.ui.m_lblv:setString("Lv."..data.otherLevel)
    --战力
    self.ui.m_lbZhanli:setString(CC_CMDITOA(atoi(data.otherPower)))
    --体力
    self.ui.m_lbTili:setString(atoi(data.otherCurForce) .. "/" .. atoi(PVEDataCtl:getMaxActionForce()))

    self.ui.m_lbTitle:setString(getLang("52630480"))
    local timeStr = os.date("%Y-%m-%d %H:%M:%S",tonumber(data.lastLoginTime or 0)/1000)
    self.ui.m_lbDesc:setString(getLang("52630479",timeStr))
end
function PVEOtherRoleView:setExp(data)
    local curExp = atoi(data.otherExp)
    local maxExp = atoi(data.otherMaxExp)
    local maxExpStr = curExp < maxExp and maxExp or "∞"
    self.ui.m_lbExp:setString(curExp.."/"..maxExpStr)
    self:setHpBarPro(self.ui.m_clipBlue,curExp/maxExp)
end
--血条
function PVEOtherRoleView:setHPBar(curToops, hurtToops, maxToops)
    local greenPro = curToops / maxToops
    local redPro = (curToops + hurtToops) / maxToops
    local bloodStr = ""
    if curToops == maxToops then
        bloodStr = curToops
    elseif hurtToops == maxToops then
        bloodStr = hurtToops
    else
        bloodStr = curToops.."/"..hurtToops
    end
    -- self.ui.m_lbBlood:setString(bloodStr)
    self:setHpBarPro(self.ui.m_clipGreen,greenPro)
    self:setHpBarPro(self.ui.m_clipRed,redPro)
end

function PVEOtherRoleView:setHpBarPro(bar,pro)
    local rect = bar:getClippingRegion()
    rect.width = HP_BAR_WIDTH * pro
    bar:setClippingRegion(rect)
end



function PVEOtherRoleView:addEquip(equip)
    self.ui.m_nodeEquip:removeAllChildren()
    local posX = 0
    local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
    for k, v in ipairs(equip.wornEquipArr) do
        local icon = EquipUitls.createPveEquipIcon(v.configId, 40,v.useTimes)
        self.ui.m_nodeEquip:addChild(icon)
        icon:setPositionX(posX)
        posX = posX + 60
    end
end




function PVEOtherRoleView:onEnter()
    gNotifierCenter:listen("PVEOtherRoleView:updateView", self.updateView, self)
    gNotifierCenter:listen("PVEOtherRoleView:closeUi", self.cloceUi, self)
end

function PVEOtherRoleView:onExit()
    gNotifierCenter:ignoreScope(self)
   
end

function PVEOtherRoleView:cloceUi()
    self:call("closeSelf")
   
end

function PVEOtherRoleView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function PVEOtherRoleView:onTouchMoved(x, y)

end

function PVEOtherRoleView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end
return PVEOtherRoleView
