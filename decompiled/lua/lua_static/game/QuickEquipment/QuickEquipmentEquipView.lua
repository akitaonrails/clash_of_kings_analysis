--[[
    一键切换：装备
]]
local QuickEquipmentEquipView = class("QuickEquipmentEquipView",
    function()
        return cc.Layer:create()
    end
)
QuickEquipmentEquipView.__index = QuickEquipmentEquipView

local longJingIconOffset = 120
local NewHeroEquipPanel = Drequire("game.hero.NewUI.NewHeroEquipPanel")

function QuickEquipmentEquipView:create(param)
	local view = QuickEquipmentEquipView.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function QuickEquipmentEquipView:initView(param)
    -- dump(param,"QuickEquipmentEquipView:initView")
    self.viewSize = param.viewSize
    self.v_heroInfo = param.heroInfo
    self.saveBtn = param.saveBtn

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 100, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 305, true)
    if CCLoadSprite:call("loadDynamicResourceByName", "newHero") then
        CCLoadSprite:call("loadDynamicResourceByName", "newHero_head")
    end

    -- 因按钮过多，故而在此处理函数
    for i = 1, 7 do
        self["onClickEquip"..i] = function ()
            self:onClickEquip(i)
        end
    end

    local proxy = cc.CCBProxy:create()
    local ccbiURL = "QuickEquipmentEquipView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("QuickEquipmentEquipView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:setContentSize(self.viewSize)
    self:addChild(nodeccb)
    nodeccb:setPositionY(self.viewSize.height)
    CCCommonUtilsForLua:setButtonTitle(self.m_btnTakeOff, getLang("119003"))        --119003=卸下
    CCCommonUtilsForLua:setButtonTitle(self.m_btnGetConfig, getLang('173111'))      --173111=读取当前配置
    local baseBgNode = cc.Node:create()
    self.node_general:addChild(baseBgNode, -1)
    -- baseBgNode:setPosition(cc.p(self.viewSize.width*0.5, 0 - self.viewSize.height*0.5))
    local baseLayerColor = cc.LayerColor:create(cc.c4b(0,0, 0, 127))
    baseLayerColor:setContentSize(self.viewSize)
    baseLayerColor:setPositionY(0 - self.viewSize.height)
    nodeccb:addChild(baseLayerColor, -1)

    local scale = 1
    local contentNodeSize = self.m_equipContentNode:getContentSize()
    local height = self.viewSize.height - contentNodeSize.height - longJingIconOffset
    local offset = 200
    if height < offset then
        -- 下方框小于300 补足
        scale = 1 -  (offset - height)/contentNodeSize.height
        if scale < 0.8 then
            scale = 0.8
        end
    end
    self.m_equipContentNode:setScale(scale)
    self.listViewSize = cc.size(640, self.viewSize.height - self.m_equipContentNode:getContentSize().height * scale)
    self.m_equipListNode:setPositionY(0 - self.m_equipContentNode:getContentSize().height * scale)
    self.listViewPosY = self.m_equipListNode:getPositionY()
    self.m_equipListNode:setContentSize(self.listViewSize)

    self.takeOffBtnPosY = self.m_btnTakeOff:getPositionY()

    local bgPic = "hero_bg_1.png"
    local cf = CCLoadSprite:call("getSF",bgPic)
    if cf then
        local spr = CCLoadSprite:call("createSprite", bgPic)
        local sprSize = spr:getContentSize()
        spr:setScaleX(self.viewSize.width / sprSize.width)
        spr:setScaleY(self.viewSize.height / sprSize.height)
        baseBgNode:addChild(spr)
    end

    if self.v_heroInfo.type == 0 then  --领主
        CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon_middle")
        callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 307, true)
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local spriteHero = CCLoadSprite:createSprite(playerInfo:call("getBodyPic"))
        local heroSize = spriteHero:getContentSize()

        local scale = self.viewSize.height / (heroSize.height)
        if scale > 2 then
            scale = 2
        end
        spriteHero:setScale(scale)
        spriteHero:setAnchorPoint(ccp(0.5, 1))
        spriteHero:ignoreAnchorPointForPosition(false)
        -- spriteHero:setPosition(cc.p(0, self.viewSize.height))
        baseBgNode:addChild(spriteHero)
    else    --英雄
        local heroId = self.v_heroInfo.hero.id
        local spriteHero = HeroManager.createHeroBody(heroId, self.viewSize.height)
        local anchor = spriteHero:getAnchorPoint()
        spriteHero:setAnchorPoint(cc.p(anchor.x, 1))
        baseBgNode:addChild(spriteHero)
        --英雄形象资源上面有很多透明像素 估往上提120像素显示
        self.node_general:setPositionY(self.node_general:getPositionY() + 120)
    end

    return true
end

-- 【awen】读取当前配置
function QuickEquipmentEquipView:onClickGetConfig(  )
    Dprint('QuickEquipmentEquipView:onClickGetConfig')
    local _size = 6
    local _heroId = self.v_heroId
    if self.v_heroInfo.type == 0 then --领主
        _size = 7
        _heroId = ''
    end

    local function confirmFunc()
        local _isNeedSave = false
        -- 拷贝当前配置
        for i=1,_size do
            local equipId = EquipmentController:call("FindOnEquipBySite", tonumber(i-1), tostring(_heroId))

            local equipList = self.v_equipList[i]    -- 该类型装备列表
            local oldEquipId = self.v_heroEquip[i]
            
            -- Dprint('QuickEquipmentEquipView:onClickGetConfig 0-',i,oldEquipId,equipId)
            -- dump(equipList, 'QuickEquipmentEquipView:onClickGetConfig 1')
            if oldEquipId~=equipId then
                if string.len(equipId)>0 then
                    _isNeedSave = true
                end
                if oldEquipId then
                    equipList[oldEquipId].m_on = false
                    equipList[oldEquipId].m_heroId = ""
                    self.v_heroEquip[i] = nil
                end
                if equipId and string.len(equipId)>0 then
                    equipList[equipId].m_on = true
                    equipList[equipId].m_heroId = self.v_heroId
                    self.v_heroEquip[i] = equipId
                end
            end
            self:refreshOneEquip(i)
        end
        self:selectEquip(self.selectIndex, true)
        Dprint('QuickEquipmentEquipView:onClickGetConfig 3 ',tostring(_isNeedSave))
        if _isNeedSave then
            self.v_hasChanged = true
            self.saveBtn:setEnabled(true)
        end

        LuaController:flyHint("", "", getLang("173123"))    -- 173123=读取配置成功
    end

    for i=1,_size do
        local equipId = EquipmentController:call("FindOnEquipBySite", tonumber(i-1), tostring(_heroId))
        if equipId and string.len(equipId)>0 then
            if self.v_equipList[i][equipId].m_on and self.v_equipList[i][equipId].m_heroId~=self.v_heroId then
                -- 173122=有部分装备正在被领主或其他英雄使用中，您确定要这么做吗？
                local view = YesNoDialog:show(getLang("173122", self.v_vipLimitMin), confirmFunc)
                YesNoDialog:showCancelButton(view)
                return
            end
        end
    end

    confirmFunc()
end

function QuickEquipmentEquipView:onShow()
    if CCCommonUtilsForLua:isFunOpenByKey("quick_equip_optimize") then
        QuickEquipmentController.getInstance():initCurEquipData()
    else
        QuickEquipmentController.getInstance():initEquipData()
    end
    self:initEquip()
    self:setListSize()
    self:refreshView(true)
    self.v_hasChanged = false
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentEquipView:initEquip()
    local _heroId = SettingListPlayerId
    if self.v_heroInfo.type == 1 then   --英雄
        _heroId = self.v_heroInfo.hero.id
    end
    self.v_heroId = _heroId

    self.v_equipList = QuickEquipmentController.getInstance():getEquipData()
    -- dump(self.v_equipList,'QuickEquipmentEquipView:initEquip equipList')
    local heroEquip = {}
    for i = 1, 7 do
        for key, equipData in pairs(self.v_equipList[i] or {}) do
            if equipData and equipData.m_on and _heroId == equipData.m_heroId then
                heroEquip[i] = key
                break
            end
        end
    end
    self.v_heroEquip = heroEquip
    -- dump(self.v_heroEquip,'QuickEquipmentEquipView:initEquip heroEquip')
end

function QuickEquipmentEquipView:setListSize()
    if self.v_heroInfo.type == 1 then --英雄
        self.m_equipListNode:setPositionY(self.listViewPosY)
        self.m_equipListNode:setContentSize(self.listViewSize)
        self.node_wuqiTitle:setPositionY(self.listViewPosY + 15) -- m_labelEquipName
        -- self.m_btnGetConfig:setPositionY(self.listViewPosY + 10)
        self.m_btnTakeOff:setPositionY(self.takeOffBtnPosY)
        self.node_equip7:setVisible(false)
        self.m_line7:setVisible(false)
    else    --领主
        self.m_line7:setVisible(true)
        self.node_equip7:setVisible(true)
        self.m_btnTakeOff:setPositionY(self.takeOffBtnPosY - longJingIconOffset)
        self.m_equipListNode:setPositionY(self.listViewPosY - longJingIconOffset)
        self.node_wuqiTitle:setPositionY(self.listViewPosY - longJingIconOffset + 15) -- m_labelEquipName
        -- self.m_btnGetConfig:setPositionY(self.listViewPosY - longJingIconOffset + 10)
        self.m_equipListNode:setContentSize(cc.size(self.listViewSize.width, self.listViewSize.height - longJingIconOffset))
    end
end

function QuickEquipmentEquipView:refreshOneEquip(i)
    local m_selectBg = self["m_selectBg"..i]        -- 选择框
    local m_equipNode = self["m_equipNode"..i]      -- 装备node
    local m_equipClose = self["m_equipClose"..i]    -- 无装备表示
    local m_eLvBg = self["m_eLvBg"..i]              -- 等级底框
    local m_equipLabel = self["m_equipLabel"..i]    -- 等级label
    local m_equipMark = self["m_equipMark"..i]      -- 有新装备的标志
    local node_equip = self["node_equip" .. i] -- 装备节点rootNode

    self["m_selectBg"..i]:setVisible(false)

    m_equipNode:removeAllChildren()
    -- 是否有装备
    local equipKey = self.v_heroEquip[i]
    Dprint('QuickEquipmentEquipView:refreshOneEquip equipKey',equipKey, i)
    if equipKey then
        -- 有装备
        node_equip:getChildByTag(2):setVisible(false)
        m_equipClose:setVisible(false)
        m_equipMark:setVisible(false)
        m_eLvBg:setVisible(true)
        m_equipLabel:setVisible(true)
        
        --【Awen】lua装备图标
        if CCCommonUtilsForLua:isFunOpenByKey("lua_equip_icon") then
            Drequire("game.equipment.EquipmentIcon"):createByNodeAndData(m_equipNode, {eUuid=equipKey, size=90, labelLevel=m_equipLabel, suit=1})
        else
            local equipList = self.v_equipList[i]
            local equipInfo = equipList[equipKey].equipData
            local equipId = equipInfo:call("getEquipId")
            Dprint('QuickEquipmentEquipView:refreshOneEquip equipId',equipId)
            local quality = equipInfo:call("getColor")
            local bgPic = CCCommonUtilsForLua:call("getToolBgByColor", quality)
            local bgSpr = CCLoadSprite:call("createSprite", bgPic)
            CCCommonUtilsForLua:call("setSpriteMaxSize", bgSpr, 90, true)
            m_equipNode:addChild(bgSpr)

            local pic = CCCommonUtilsForLua:call("getIcon", tostring(equipId))
            local spr = CCLoadSprite:call("createSprite", pic, 4)
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
            m_equipNode:addChild(spr)

            local bgKuangPic = ""
            if quality == 0 then
                bgKuangPic = "icon_kuang_bai.png"
            elseif quality == 1 then
                bgKuangPic = "icon_kuang_lv.png"
            elseif quality == 2 then
                bgKuangPic = "icon_kuang_lan.png"
            elseif quality == 3 then
                bgKuangPic = "icon_kuang_zi.png"
            elseif quality == 4 then
                bgKuangPic = "icon_kuang_cheng.png"
            elseif quality == 5 then
                bgKuangPic = "icon_kuang_jin.png"
            end

            if bgKuangPic ~= "" then
                local kuangSpr = CCLoadSprite:call("createSprite", bgKuangPic)
                m_equipNode:addChild(kuangSpr)
            end

            local lvStr = "Lv."
            local level = equipInfo:call("getLevel")
            lvStr = lvStr..tostring(level)
            m_equipLabel:setString(lvStr)

            -- 强化等级
            if CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") and equipInfo:call("getCanStrength") then
                local _strengthLv = atoi(equipInfo:call("getStrengthLevel"))
                if _strengthLv > 0 then
                    local _sprName = "equipment_strength_" .. _strengthLv .. ".png"
                    local _sprFrame = CCLoadSprite:call("getSF", _sprName)
                    if _sprFrame then
                        local _sprIcon = CCLoadSprite:createSprite(_sprName)
                        _sprIcon:setScale(1.1)
                        _sprIcon:setPosition(cc.p(35, 45))
                        m_equipNode:addChild(_sprIcon)
                    end
                end
            end          
    
            local isSuit = equipInfo:call("isSuitEquip")
            if CCCommonUtilsForLua:call("isFunOpenByKey", "suit") and isSuit then
                local suitPar = "LordSuitO_"
                if quality == 5 then
                    suitPar = "LordSuitY_"
                end
    
                for j=0,2 do
                    local particle = ParticleController:call("createParticle", suitPar..tostring(j))
                    particle:setScale(1.2)
                    m_equipNode:addChild(particle, -1)
                end
            end
        end          
    else
        m_equipClose:setVisible(true)
        node_equip:getChildByTag(2):setVisible(true)
        m_equipMark:setVisible(false)
        m_eLvBg:setVisible(false)
        m_equipLabel:setVisible(false)
    end
end

-- 刷新界面显示
function QuickEquipmentEquipView:refreshView(refresh)
    -- self.selectIndex = 1
    for i = 1, 7 do
        self:refreshOneEquip(i)
    end
    -- dump(self.v_heroEquip,'QuickEquipmentEquipView:refreshView ')
    self:selectEquip(self.selectIndex or 1, refresh)
end

function QuickEquipmentEquipView:selectEquip(index, refresh)
    Dprint('QuickEquipmentEquipView:selectEquip',index,refresh)
    if self.selectIndex == index and not refresh then
        return
    end
    -- 旧的选中处理
    if self.selectIndex then
        self["m_selectBg"..self.selectIndex]:setVisible(false)
    end
    self.selectIndex = index
    self["m_selectBg"..self.selectIndex]:setVisible(true)

    -- 是否有装备
    local equipKey = self.v_heroEquip[index]

    if equipKey then
        self.node_equipContent:setVisible(true)
        local equipList = self.v_equipList[index]
        Dprint('QuickEquipmentEquipView:selectEquip index ',index,equipKey)
        -- dump(equipList, 'QuickEquipmentEquipView:selectEquip equipList')
        local equipInfo = equipList[equipKey].equipData
        local showDias = equipInfo:getProperty("showDias")  
        local totalHeight = -3
        self.node_equipContentCell:removeAllChildren()
        -- local labelNode = cc.Node:create()
        -- self.node_equipContentCell:addChild(labelNode)
            --强化属性数值提升
        local itemId = equipInfo:call("getEquipId")
        local isCanStrength = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(itemId), "isStrengthen")
        local strengthLevel = 0
        if isCanStrength == "1" and CCCommonUtilsForLua:isFunOpenByKey("equipment_strengthen") then
            strengthLevel = equipInfo:call("getStrengthLevel") or 0
        end

        local equipName = getLang(tostring(equipInfo:call("getName")))
        if strengthLevel > 0 then equipName = equipName .. "+" .. strengthLevel end
        self.txt_equipContentTitle:setString(equipName)

        --随机属性数量
        local extraCount = equipInfo:getProperty("extraCount")
        for v = 1, 9, 1 do
            if showDias[v] ~= nil then
                local _color = v > extraCount and cc.c3b(0,255,255) or cc.c3b(236,220,170)
                local labelHeight = self:addLabel(getLang(tostring(showDias[v])),18,_color,cc.p(-170, totalHeight), self.node_equipContentCell)
                local valueShow = tostring(equipInfo:call("getBuffStr",v,strengthLevel))
                self:addLabel(valueShow,18,_color,cc.p(100, totalHeight), self.node_equipContentCell)
                totalHeight = totalHeight - labelHeight - 3
            end
        end

        --【Awen】宝石buff
        if CCCommonUtilsForLua:isFunOpenByKey("gem") then
            local _data = require("game.equipment.gem.EquipmentGemController").getInstance():getGemEffectByUuid(equipInfo:call("getGems"))
            for i = 1, #_data do
                local _color = cc.c3b(236,220,170)
                local labelHeight = self:addLabel(getLang(_data[i].dialog),18,_color,cc.p(-170, totalHeight), self.node_equipContentCell)
                local valueShow = "+" .. _data[i].value
                self:addLabel(valueShow,18,_color,cc.p(100, totalHeight), self.node_equipContentCell)
                totalHeight = totalHeight - labelHeight - 3
            end
        end

        totalHeight = math.abs(totalHeight) + 40
        self.img_equipContentBg:setScaleY(totalHeight / self.img_equipContentBg:getContentSize().height) 
        self.m_btnTakeOff:setVisible(true)
    else
        self.node_equipContent:setVisible(false)
        self.m_btnTakeOff:setVisible(false)
    end

    local titleDialog = 0
    if index <= 6 then
        titleDialog = 119013+index
    else
        titleDialog = 111664
    end
    self.m_labelEquipName:setString(getLang(tostring(titleDialog)))

    local function equipCallBack(equipId)
        self:putOnEquipClick(equipId)
    end

    -- 装备列表显示
    local dataTbl = {}
    dataTbl.baseNode = self.m_equipListNode
    dataTbl.heroId = self.v_heroId
    dataTbl.equipType = index
    dataTbl.equipPutOnFun = equipCallBack
    dataTbl.extendData = self.v_equipList[index]
    self.m_equipListNode:removeAllChildren()

    local bgLayer = cc.LayerColor:create(cc.c4b(0, 0, 0, 153))
    bgLayer:setContentSize(cc.size(self.m_equipListNode:getContentSize().width,self.m_equipListNode:getContentSize().height+38))
    self.m_equipListNode:addChild(bgLayer)

    local equipPanel = NewHeroEquipPanel:create(dataTbl)
    
    self.m_equipListNode:addChild(equipPanel)
    self.m_equipPanel = equipPanel
end


function QuickEquipmentEquipView:addLabel(labelText,fontSize,color3b,pos, baseNode)
    local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
    label:setColor(color3b)
    label:setAnchorPoint(0, 1)
    baseNode:addChild(label)
    label:setPosition(pos)
    if label:getContentSize().width > 260 then
        label:setScale(260 / label:getContentSize().width)
    end
    return label:getContentSize().height
end

-- 卸下
function QuickEquipmentEquipView:onTakeOffClick()
    self:putOnEquip()
end

-- 点击某个装备
function QuickEquipmentEquipView:onClickEquip(index)
    self:selectEquip(index)
end

function QuickEquipmentEquipView:putOnEquipClick(equipId)
    -- dump("QuickEquipmentEquipView:putOnEquip(equipId) is: "..equipId)
    local function confirmFunc()
        self:putOnEquip(equipId)
    end

    if equipId then
        local equipList = self.v_equipList[self.selectIndex]    -- 该类型装备列表
        if equipList[equipId].m_on then
            local onwerName = ""
            if equipList[equipId].m_heroId == SettingListPlayerId then
                -- 领主穿戴
                onwerName = "169702"
            else
                onwerName = CCCommonUtilsForLua:call("getPropById", equipList[equipId].m_heroId,"title")
            end
            local dialog = YesNoDialog:show(getLang("169703",getLang(onwerName)), confirmFunc)
            dialog:call("showCancelButton");
            return
        end
    end
    confirmFunc()
end

function QuickEquipmentEquipView:putOnEquip(equipId)
    Dprint('QuickEquipmentEquipView:putOnEquip',equipId)
    local equipList = self.v_equipList[self.selectIndex]    -- 该类型装备列表

    local oldEquipId = self.v_heroEquip[self.selectIndex]
    
    if oldEquipId then
        equipList[oldEquipId].m_on = false
        equipList[oldEquipId].m_heroId = ""
        self.v_heroEquip[self.selectIndex] = nil
    end
    if equipId then
        equipList[equipId].m_on = true
        equipList[equipId].m_heroId = self.v_heroId
        self.v_heroEquip[self.selectIndex] = equipId
    end
    self:refreshOneEquip(self.selectIndex)
    self:selectEquip(self.selectIndex, true)
    self.v_hasChanged = true
    self.saveBtn:setEnabled(true)
end

function QuickEquipmentEquipView:reset()
    -- dump(self.v_heroEquip, 'QuickEquipmentEquipView:reset v_heroEquip')
    for index, equipId in pairs(self.v_heroEquip) do
        local equipList = self.v_equipList[index]    -- 该类型装备列表
        equipList[equipId].m_on = false
        equipList[equipId].m_heroId = ""
        self.v_heroEquip[index] = nil
    end
    self:refreshView(true)
    self.v_hasChanged = true
    self.saveBtn:setEnabled(true)
end

function QuickEquipmentEquipView:saveData()
    if self.v_hasChanged then
        QuickEquipmentController.getInstance():saveSettingData()
        self.v_hasChanged = false
        self.saveBtn:setEnabled(false)
        CCSafeNotificationCenter:postNotification("QuickEquipment_saveData")
    end
end


function QuickEquipmentEquipView:checkChanged()
    return self.v_hasChanged
end

function QuickEquipmentEquipView:onTouchBegan(x, y)
    return true
end

function QuickEquipmentEquipView:onTouchMoved(x, y)

end

function QuickEquipmentEquipView:onTouchEnded(x, y)

end

return QuickEquipmentEquipView

