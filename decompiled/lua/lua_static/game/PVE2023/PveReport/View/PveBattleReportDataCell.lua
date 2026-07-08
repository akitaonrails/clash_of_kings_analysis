---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报 数据视图Cell类
---------------------------------------------------------------------------------------------
local PveBattleReportDataCell = class("PveBattleReportDataCell", cc.TableViewCell)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportDataCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportDataCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.m_ctrl = PveReportMgr.getInstance()
    self.m_query = self.m_ctrl:getBattleReportQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveBattleReportDataCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_bg:setVisible(math.mod(idx, 2) == 1)
    if info.__xmlData.name then
        self.ui.m_nameTxt:setString(getLang(info.__xmlData.name))
    else
        self.ui.m_nameTxt:setString("")
    end 
    self.ui.m_showRoot:removeAllChildren()
    for i = 1, 5 do
       self.ui['m_desTxt' .. i]:setString('')
    end

    local showCount = sizen(info.__cacheData)
    local posTbl = {1,2,3,4,5}
    if showCount == 1 then
        posTbl = {3}
    elseif showCount == 2 then
        posTbl = {2, 4}
    elseif showCount == 3 then
        posTbl = {2, 3, 4}
    elseif showCount == 4 then
        posTbl = {2, 3, 4, 5}
    end
    for k,pos in ipairs(posTbl) do
        local label = self.ui['m_desTxt' .. pos]
        local infoValue = info.__cacheData[k] 
        if infoValue then
            if info.__xmlData and info.__xmlData.info == "soldierId" then
                local picSpr = PVEDataCtl:getArmyTagIconById(infoValue)
                local icon = utils.getSafeSprite(picSpr, "DBS10_troop_1.png")
                icon:setScale(0.5)
                icon:setPosition(ccp(label:getPosition()))
                self.ui.m_showRoot:addChild(icon)
            elseif info.__xmlData 
            and (info.__xmlData.info == "equip1" 
                or info.__xmlData.info == "equip2") 
            and not table.isNilOrEmpty(infoValue) then
                local node = cc.Node:create()
                local itemData = {
                    type = 5,
                    itemId = infoValue.configId,
                }
                LibaoCommonFunc.createItemInfoShow(itemData, node, 40, nil, nil, nil, true, nil, nil, infoValue)
                node:setPosition(ccp(label:getPosition()))
                self.ui.m_showRoot:addChild(node)
            elseif type(infoValue) == "table" then
                label:setString('')
                local icon
                if infoValue.monsterId then
                    icon = self:setMonsterData(infoValue)
                elseif infoValue.uid then
                    icon = self:setRoleData(infoValue)
                end
                if icon then
                    local pos_x,pos_y = label:getPosition()
                    icon:setPosition(ccp(pos_x, pos_y + 15))
                    self.ui.m_showRoot:addChild(icon)
                end
            else
                label:setString(infoValue)
            end
        else
            label:setString('')
        end
    end
end
---------------------------------------------------------------------------------------------
-- setMonsterData -- 设置怪物函数
---------------------------------------------------------------------------------------------
function PveBattleReportDataCell:setMonsterData(monsterData)
    local baseNode = cc.Node:create()
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 80, true)
    local monsterPic = self.m_query:getMonsterIcon(monsterData.monsterId)
    local spr = utils.getSafeSprite(monsterPic, monsterPic)
    spr:setScale(0.4)
    baseNode:addChild(spr)
    return baseNode
end
---------------------------------------------------------------------------------------------
-- setRoleData -- 设置角色函数
---------------------------------------------------------------------------------------------
function PveBattleReportDataCell:setRoleData(roleData)
    local u_info = roleData.u_info
    local pic = u_info and u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local baseNode = cc.Node:create()
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 80, true)

    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.2)
    baseNode:addChild(head)
    local picVer = tonumber(u_info and u_info.picVer or 0)
    local uid = roleData.uid
    local picfraId = u_info and u_info.picfraId
    picfraId = picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, "", picVer, 65)
    baseNode:addChild(headIcon)
    return baseNode
end
return PveBattleReportDataCell
