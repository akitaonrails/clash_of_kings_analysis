--pve角色复活
local PVERoleReviveView = class("PVERoleReviveView",
    function ( )
        return PopupBaseView:create()
    end)

PVERoleReviveView.__index = PVERoleReviveView

local SHOW_TYPE = {
    SELF_REVIVE = 1,
    OTHERS_REVIVE = 2,
    DEDUCT_INFO = 3
}
local HP_BAR_WIDTH = 250

function PVERoleReviveView:create(data)
    local view = PVERoleReviveView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVERoleReviveView.ccbi",0,nil,true,{"onClickBtnRevive1","onClickBtnRevive2","onClickBtnSend","onClickBtnRevive3","onClickBtnConfirm"})
    if view:initView(data) then
        return view
    end
end

function PVERoleReviveView:initView(data)
    registerNodeEventHandler(self)
    self:registerTouchFuncs()
    tolua.cast(self.ui.m_clipRed, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    self.type = data.type
    self.reviveTime = data.reviveTime
    self.lastTroopTime = 0
    self.canRevive = false
    self.reviveTroopNum = 0
    self.pointId = data.pointId
    self.redPro = 0
    self.greenPro = 0
    self:setHpBarPro(self.ui.m_clipGreen, 0)
    self:setHpBarPro(self.ui.m_clipRed, 0)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive1, getLang("52630469"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive2, getLang("52630470"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRevive3, getLang("52630474"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("380109"))
    self.m_equipUtils = PveEquipmentMgr.getInstance():getEquipUtils()
    if self.type == SHOW_TYPE.SELF_REVIVE then
        PVEDataCtl:reviveSelfInfo()
    elseif self.type == SHOW_TYPE.OTHERS_REVIVE then 
        PVEDataCtl:rescueOthersInfo(self.pointId)
    else  
        self.parent = data.parent
        self:updateView(data)
    end
    return true
end

function PVERoleReviveView:onClickBtnRevive1()
    PVEDataCtl:reviveSelfPay()
    self:call("closeSelf")
end

function PVERoleReviveView:onClickBtnRevive2()
    local infos = {}

    local query = PveEquipmentMgr.getInstance():getEquipQuery()
    for k, v in ipairs(self.equipList) do
        local equipData = query:getEquipInfoByUuid(v)
        if not table.isNilOrEmpty(equipData) then
            equipData.type = 5
            table.insert(infos, equipData)
        end
    end

    for k, v in ipairs(self.costList) do
        local itemData = {
            type = 0,
            itemId = v.itemId,
            num = atoi(v.nu)
        }
        table.insert(infos, itemData)
    end

    local function doDeleteEquip()
        local selectData = self.m_discartSelectData
        local pArr = CCArray:create()
        for _,equipData in pairs(selectData) do
            pArr:addObject(CCString:create(equipData.uuid))
        end
        self.m_equipCommond:reqPveEquipDiscardBatch(pArr)
        self.m_hadInit = false
        self.m_discartSelectData = {}
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE)
    end

    local okCallBack = function ()
        self:okCallBack()
    end
    local data = {infos = infos,title = getLang("52630470"),desc = getLang("52630471"), okCallBack=okCallBack}
    local view = Drequire("game.PVE2023.PveBag.PveDiscardListView"):create(data,-1)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function PVERoleReviveView:onClickBtnSend()
    self:call("closeSelf")
end

function PVERoleReviveView:onClickBtnRevive3()
    PVEDataCtl:rescueOther(self.pointId)
    self:call("closeSelf")
end

function PVERoleReviveView:okCallBack()
   self:onClickBtnConfirm()
end

function PVERoleReviveView:onClickBtnConfirm()
    PVEDataCtl:reviveSelfInstant()
    if self.parent then
        self.parent:call("closeSelf")
    end
    self:call("closeSelf")
end

function PVERoleReviveView:updateView(data)
    local titleStr = ""
    if self.type == SHOW_TYPE.SELF_REVIVE then
        titleStr = "681493"
        self.lastTroopTime = atoi(data.lastToopTime)/1000
        self.equipList = data.equipList or {}
        self.costList = data.costList or {}
        local isDead = getTimeStamp() > self.reviveTime + self.lastTroopTime 
        local desc = isDead and "52630478" or "52630468"
        self.ui.m_lbDesc2:setString(getLang(desc))

        if data.payItem and data.payItem.itemId then
            local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", data.payItem.itemId, "icon")
            self.ui.m_sprCost:setSpriteFrame(CCLoadSprite:call("getSF",  pic..".png") )
            CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprCost, 80, true)  
            self.ui.m_sprCost:setVisible(PVEDataCtl.user_99 <= 0)
        end
        self:update()
    elseif self.type == SHOW_TYPE.OTHERS_REVIVE then
        titleStr = "52630024"
        self.lastTroopTime = atoi(data.lastToopTime)/1000
        self.canRevive = data.isConnected and data.isDis
        self.reviveTroopNum = atoi(data.toToops)
         --兵种图标
        local picSpr = PVEDataCtl:getArmyTagIconById(data.armyId or "")
        local sf1 = utils.getSafeSpriteFrame(picSpr, "blankFrame.png")
        self.ui.m_sprArmy:setSpriteFrame(sf1)
        self.ui.m_sprArmy:setScale(30 / self.ui.m_sprArmy:getContentSize().width)

        --头像
        local info_pic = data.pic
        local info_picVer = data.picVer
        local info_uid = data.puid or ""
        local info_picfraId = data.picfraId or ""
        local name = data.name
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, "", info_picVer, 70)
        self.ui.m_nodeHead:removeAllChildren()
        self.ui.m_nodeHead:addChild(headIcon)
        self.ui.m_lbName:setString(name)
        self.ui.m_lbHP:setString("HP")
        --hp
        self:setHPBar(atoi(data.otherCurToops), atoi(data.otherHurtToops), PVEDataCtl:getMaxToops())
        local instance = PVEMapController:call("getInstance")
        local pos = instance:call("getTilePtByIndex", self.pointId)
        self.ui.m_lbPos:setString(string.format("(%d,%d)",pos.x,pos.y))
        self:addEquip(data.equip)

        --战力
        self.ui.m_lbZhanli:setString(CC_CMDITOA(atoi(data.otherPower)))
        --体力
        self.ui.m_lbTili:setString(atoi(data.otherCurForce) .. "/" .. atoi(PVEDataCtl:getMaxActionForceWithEffect()))

        self:update()
    else
        self.ui.m_lbDesc3:setString(getLang("52630471"))
        titleStr = "52630470"
        local equipList = data.equipList
        local costList = data.costList
        self:addCost(equipList, costList)
    end
    self.ui.m_lbTitle:setString(getLang(titleStr))
    self.ui["m_node" .. atoi(self.type)]:setVisible(true)
end

--血条
function PVERoleReviveView:setHPBar(curToops, hurtToops, maxToops)
    local greenPro = curToops / maxToops
    local redPro = (curToops + hurtToops) / maxToops
    local bloodTbl = { curToops, "/", hurtToops, "/", math.max(0, maxToops - (curToops + hurtToops)) }
    self.ui.m_lbBlood:setString(table.concat(bloodTbl))

    if self.greenPro ~= greenPro  then
       self:playBarAction(self.greenPro,greenPro,self.ui.m_clipGreen)
       self.greenPro = greenPro
    end
    if self.redPro ~= redPro then
       self:playBarAction(self.redPro,redPro,self.ui.m_clipRed)
       self.redPro = redPro
    end
end

function PVERoleReviveView:setHpBarPro(bar,pro)
    local rect = bar:getClippingRegion()
    rect.width = HP_BAR_WIDTH * pro
    bar:setClippingRegion(rect)
end

function PVERoleReviveView:playBarAction(startPro,endPro,bar)
	local time = math.abs( endPro - startPro ) * 1
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
          self:setHpBarPro(bar,pro)
	end)
	bar:stopAllActions()
	bar:runAction(action)
end

function PVERoleReviveView:addEquip(equip)
    self.ui.m_nodeEquip:removeAllChildren()
    local posX = -100
    for k, v in ipairs(equip) do
        local icon = utils.makeGoodsIcon(v, 1, '42', {"icon_kuang.png",
        55,1,{cc.c3b(255, 255, 255),12} })
        self.ui.m_nodeEquip:addChild(icon)
        icon:setPositionX(posX)
        posX = posX + 60
    end
end

function PVERoleReviveView:addCost(equip, cost)
    self.ui.m_nodeTableView:removeAllChildren()
    local query = PveEquipmentMgr.getInstance():getEquipQuery()
    

    local len = #equip + #cost - 1
    local posX = -len/2 * 80
    for k, v in ipairs(equip) do
        local equipData = query:getEquipInfoByUuid(v)
        if not table.isNilOrEmpty(equipData) then
            local nodeEuqip = cc.Node:create()
            local icong_bg = utils.getSafeSprite("icon_kuang.png","icon_kuang.png")
            local icong_bg_size = icong_bg:getContentSize()
            nodeEuqip:addChild(icong_bg)
            local i_scale = (55 + 15) / icong_bg_size.width
            icong_bg:setScale(i_scale)
    
            local nodeItem = cc.Node:create()
            local itemData = {
                type = 5,
                itemId = equipData.configId,
            }
            LibaoCommonFunc.createItemInfoShow(itemData, nodeItem, 55, nil, nil, nil, true, nil, nil, equipData)
            nodeEuqip:addChild(nodeItem)
            self.ui.m_nodeTableView:addChild(nodeEuqip)
            nodeEuqip:setPositionX(posX)
            posX = posX + 80
        end
    end

    for k, v in ipairs(cost) do
        local goods_icon = utils.makeGoodsIcon(v.itemId,atoi(v.nu),nil,{"icon_kuang.png",
        55,1,{cc.c3b(255, 255, 255),12} })
        self.ui.m_nodeTableView:addChild(goods_icon)
        goods_icon:setPositionX(posX)
        posX = posX + 80
    end
end

function PVERoleReviveView:update()
    local now = getTimeStamp()
    if self.type == SHOW_TYPE.SELF_REVIVE then
        if now > self.reviveTime + self.lastTroopTime then
            self.ui.m_sprTime1:setVisible(false)
            self.ui.m_lbDesc1:setVisible(false)
            self.ui.m_btnSend:setVisible(false)
            --死亡状态
            self.ui.m_lbDesc2:setString(getLang("52630478"))
        else
            self.ui.m_sprTime1:setVisible(true)
            self.ui.m_lbDesc1:setVisible(true)
            -- self.ui.m_btnSend:setVisible(true)
            local leftTime = CC_SECTOA(self.reviveTime + self.lastTroopTime - now)
            self.ui.m_lbDesc1:setString(getLang("52630467",leftTime))
        end
    elseif self.type == SHOW_TYPE.OTHERS_REVIVE then
        if now > self.reviveTime + self.lastTroopTime then
            self.ui.m_sprTime2:setVisible(false)
            self.ui.m_lbDesc4:setVisible(false)
            self.ui.m_lbDesc6:setVisible(false)
            self.ui.m_lbDesc7:setVisible(false)
            self.ui.m_btnRevive3:setVisible(false)
            self.ui.m_lbDesc5:setString(getLang("52630476"))
        else
            self.ui.m_sprTime2:setVisible(true)
            self.ui.m_lbDesc4:setVisible(true)
            self.ui.m_btnRevive3:setVisible(true)
            local leftTime = CC_SECTOA(self.reviveTime + self.lastTroopTime - now)
            self.ui.m_lbDesc4:setString(getLang("52630467",leftTime))
            self.ui.m_lbDesc5:setString(getLang("52630472"))
            if self.canRevive then
                self.ui.m_lbDesc6:setVisible(true)
                self.ui.m_lbDesc6:setString(getLang("52630473", self.reviveTroopNum))
            else
                self.ui.m_lbDesc7:setVisible(true)
                self.ui.m_lbDesc7:setString(getLang("52630475"))
            end
        end
    end
end

function PVERoleReviveView:onEnter()
    gNotifierCenter:listen("PVERoleReviveView:updateView", self.updateView, self)
    self.entry = scheduleLuaScriptFunc(self, self.update)
end

function PVERoleReviveView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

function PVERoleReviveView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function PVERoleReviveView:onTouchMoved(x, y)

end

function PVERoleReviveView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end
return PVERoleReviveView