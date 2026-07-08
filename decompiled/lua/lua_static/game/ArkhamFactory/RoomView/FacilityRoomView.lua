--[[********************************************************************************************
 ***                                  COK - 阿卡姆炼金实验工厂                                  ***
 ***********************************************************************************************
 *                                                                                             *
 *                                        设施类型房间视图                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local BaseRoomView = Drequire("game.ArkhamFactory.RoomView.BaseRoomView")
local FacilityRoomView = class("FacilityRoomView", BaseRoomView)
local Utils = Drequire('game.formationTrain.utils.Utils')

--[[********************************************************************************************
* create -- 创建视图                                                                            *
*                                                                                             *
*=============================================================================================]]
function FacilityRoomView:create(config, netData)
    local view = FacilityRoomView.new()
    Drequire("game.ArkhamFactory.RoomView.FacilityRoomView_ui"):create(view, 0)
    if view:initView(config, netData) then
        return view
    end
end

--[[********************************************************************************************
* initView -- 初始化试图                                                                        *
*                                                                                             *
*=============================================================================================]]
function FacilityRoomView:initView(config, netData, localData)
    
    -- for index = 1, 7 do
    --     local d = {}
    --     d.facilityId = "54147903"
    --     d.level = "999"
    --     table.insert(netData.facilityArr, d)
    -- end
    gNotifierCenter:listen(Events.OnFacilityClick, self.OnFacilityClick, self)

    self.upgrade = Drequire("game.ArkhamFactory.RoomView.RoomUpgrade").new()
    self.upgrade:initWithConfig(config)

    self.facilityUpgrade = Drequire("game.ArkhamFactory.RoomView.FacilityUpgrade").new()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_roomBtn,getLang("672447")) --672447=房间
    self.ui.m_roomBtn:setEnabled(false)

    --1显示房间 2显示设施
    self.curSelectViewType = 1
    self.facilitySelectIndex = 0
    self.facilityNeedFindNext = 0
    self.isDataBack = true
    self.curPower = 0
    self:initViewWithData(config, netData, localData)
    return true
end

function FacilityRoomView:showPowerAni()
    if PowerCtrl:isOpenUpgradeFlyPower() then
        local config = ArkhamFactoryController:findAreaConfigById(self.config.areaId)
        local areaLevel = ArkhamFactoryController:getAreaLevelById(self.config.areaId)
        if config then
            local power = ArkhamFactoryController:getSingleArkhamPower(config.attr_group, areaLevel)
            local subPower = power - self.curPower
            PowerCtrl:getInstance():showPowerAni(self, subPower)
            self.curPower = power
        end
    end
end

--[[********************************************************************************************
 * refreshViewBefore -- 刷新视图前先调用此函数  重写父类方法                                         *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:refreshViewBefore()
    if self.netData.room.unlocked == "1" then 
        --已解锁
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_facilityBtn,getLang("672448")) --672448=设施
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_facilityBtn,getLang("672448").."("..getLang("683914")..")")
        self.curSelectViewType = 1
    end

    local levelConfig = self.upgrade:getLevelConfig(self.netData.room.level)
    if levelConfig ~= nil then 
        self.facilityUpgrade:setMaxLevel(levelConfig.facility_max_level)
    end
end

--[[********************************************************************************************
 * onShowRoom -- 点击了 显示房间 页签                                                             *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:onShowRoom()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.curSelectViewType = 1
    self.ui.m_roomBtn:setEnabled(false)
    self.ui.m_facilityBtn:setEnabled(true)
    self:refreshView()
end

--[[********************************************************************************************
 * onShowRoom -- 点击了 显示设施 页签                                                             *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:onShowFacility()
    if self.netData.room.unlocked ~= "1" then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("672449")) --672449=该房间尚未解锁
        return 
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    
    self.curSelectViewType = 2
    self.facilitySelectIndex = 0
    -- --dump( self ,"点击设施" )
    self.ui.m_roomBtn:setEnabled(true)
    self.ui.m_facilityBtn:setEnabled(false)
    self:refreshView()
end

--[[********************************************************************************************
 * getBaseInfoNode -- 基础信息视图                                                               *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getBaseInfoNode()
    if self.curSelectViewType == 1 then 
        return BaseRoomView.getBaseInfoNode(self)
    end

    return self:getFacilityListNode()
end

--[[********************************************************************************************
 * OnFacilityClick -- 当设施列表某一个设施点击之后，刷新 对应的设施数据                                *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:OnFacilityClick(index)
    self.facilitySelectIndex = index
    self:updateFacilityUnLockDesNode()
    self:updateFacilityUpgradeNode()
end

--[[********************************************************************************************
 * getFacilityListNode -- 设施列表 视图节点                                                       *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getFacilityListNode()
    local node = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityListNode_ui"):create(node, 0)
    self.m_FacilityListNode = Utils.createMultiColTableView({parent = node.ui.m_listRoot, owner = self})
    self.m_FacilityListNode:reloadData()
    return node
end

function FacilityRoomView:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.netData.facilityArr then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.ArkhamFactory.RoomView.FacilityCell'):create()
	end
	cell:refreshCell(self.netData.facilityArr[dataIdx], idx, self.facilitySelectIndex, true, 124, true);
	return cell
end

function FacilityRoomView:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.netData.facilityArr/4)
end

function FacilityRoomView:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 4
end

function FacilityRoomView:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 124, 124
end

--[[********************************************************************************************
 * getLockedDesNode -- 获取未解锁 描述 部分的实际节点图像                                           *
 *                     重写父类方法 未解锁时只针对房间，此时设施打不开                                *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getLockedDesNode()
    if self.lockDesNode ~= nil then 
        return self.lockDesNode
    end
    self.lockDesNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityRoomLockDesView_ui"):create(self.lockDesNode, 0)
    
    self.lockDesNode.ui.m_des:setString(getLang("672450")) --672450=解锁该房间后，可解锁下列设施
    local facilityIds = string.split(self.config.room_para,";")
    local listData = {}
    for _, v in pairs(facilityIds) do
        local data = {}
        data.facilityId = v
        data.level = 1
        table.insert(listData, data)
    end

    local cellSizeForTable = function(tab, idx)
		return 94, 94
    end
    self.lockDesNode.ui.m_factoryList:registerScriptHandler(cellSizeForTable, cc.TABLECELL_SIZE_FOR_INDEX)
    self.lockDesNode.ui:setTableViewDataSource("m_factoryList", listData)

    return self.lockDesNode
end

--[[********************************************************************************************
 * getUnLockDesNode -- 获取解锁后 描述 部分的实际节点图像                                           *
 *                     设施类型房间 在解锁后，此处展示 房间升级 描述 的图像                            *
 *                                                                                             *
 *=============================================================================================]]
 function FacilityRoomView:getUnLockDesNode()
    if self.curSelectViewType == 1 then 
        return self:getRoomUpgradeDesNode()
    end

    return self:getFacilityDesNode()
end

--[[********************************************************************************************
 * getRoomUpgradeDesNode -- 房间升级描述 视图节点                                                 *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getRoomUpgradeDesNode()
    local unLockDesRoomNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityRoomUnLockDesView_ui"):create(unLockDesRoomNode, 0)
    if self.upgrade:isMaxLevel(self.netData.room.level) then 
        gNotifierCenter:trigger(Events.OnRoomLevelMax, self.netData.room.roomId, self.netData.room.level)
        unLockDesRoomNode.ui.m_des:setString(getLang("672474")) --672474=该房间已达到最高等级
        -- self.ui.m_canUpdateFlag:setVisible(false)
        self:setCanUpdateFlagAnim(false)
    else
        if unLockDesRoomNode.ui.m_destitle ~= nil then 
            unLockDesRoomNode.ui.m_destitle:setString(getLang("672571")) --672571=下一等级
        end
        local curLevelConfig = self.upgrade:getLevelConfig(self.netData.room.level)
        local nextLevelConfig = self.upgrade:getLevelConfig(tonumber(self.netData.room.level)+1)

        if curLevelConfig ~= nil and nextLevelConfig ~=nil then 
            -- 672388=设施最大等级+{0} arkham_room_level_lua 表 facility_max_level 总量
            -- 672389=设施数量+{0} arkham_room_level_lua 表 facility_unlock 总量
            -- 672472=战斗力+{0} lua_arkham_area_level 表 power 增量

            local des = ""

            local maxLevelDiff = tonumber(nextLevelConfig.facility_max_level) - tonumber(curLevelConfig.facility_max_level)
            if maxLevelDiff > 0 then 
                des = des..getLang("672388", maxLevelDiff)
            end

            local factoryNumDiff = tonumber(nextLevelConfig.facility_unlock) - tonumber(curLevelConfig.facility_unlock)
            if factoryNumDiff > 0 then 
                if des ~= "" then 
                    des = des.."\n"
                end
                des = des..getLang("672389", factoryNumDiff)
            end

            --当前区域等级
            local curAreaLevel = ArkhamFactoryController:getAreaLevelById(self.config.areaId)
            local nextAreaLevelConfig = ArkhamFactoryController:findAreaLevelConfigByIdAndLevel(self.config.areaId, tonumber(curAreaLevel)+1)
            if nextAreaLevelConfig.power ~= nil and tonumber(nextAreaLevelConfig.power) > 0 then 
                if des ~= "" then 
                    des = des.."\n"
                end
                des = des..getLang("672472", nextAreaLevelConfig.power)
            end

            unLockDesRoomNode.ui.m_des:setString(des)
            self:checkRoomUpdateFlag()
        end
    end
    return unLockDesRoomNode
end

function FacilityRoomView:checkRoomUpdateFlag()
    if self.upgrade:isMaxLevel(self.netData.room.level) then 
        gNotifierCenter:trigger(Events.OnFacilityUpdateStatusChange, self.netData.room.roomId, false)
        return false
    end
    gNotifierCenter:trigger(Events.OnRoomLevelMax, self.netData.room.roomId, self.netData.room.level)
    local curLevelConfig = self.upgrade:getLevelConfig(self.netData.room.level)
    local facilityMaxLevelLimit = tonumber(curLevelConfig.facility_max_level)
    local allFacilityIsMaxLevel = true
    for _, v in pairs(self.netData.facilityArr) do
        if facilityMaxLevelLimit > tonumber(v.level) then 
            allFacilityIsMaxLevel = false
        end
    end
    
    self:setCanUpdateFlagAnim(allFacilityIsMaxLevel)
    -- self.ui.m_canUpdateFlag:setVisible(allFacilityIsMaxLevel)
    gNotifierCenter:trigger(Events.OnFacilityUpdateStatusChange, self.netData.room.roomId, allFacilityIsMaxLevel)
end

function FacilityRoomView:checkRoomUpdateFlagNotPostEvent(data)
    local level = self.netData.room.level
    if data and data.room then
        level = data.room.level
    end
    if self.upgrade:isMaxLevel(level) then 
        return false
    end
    local curLevelConfig = self.upgrade:getLevelConfig(level)
    local facilityMaxLevelLimit = tonumber(curLevelConfig.facility_max_level)
    local allFacilityIsMaxLevel = true
    for _, v in pairs(self.netData.facilityArr) do
        if facilityMaxLevelLimit > tonumber(v.level) then 
            allFacilityIsMaxLevel = false
        end
    end
    
    return allFacilityIsMaxLevel
end

function FacilityRoomView:setCanUpdateFlagAnim(show)
    if show then 
        if self.canUpdateAnim ~= nil then return end
        self.canUpdateAnim = utils.createSpineAnimation("sk_akamu_tanhao.atlas", "akamu_tanhao.json")
        if self.canUpdateAnim then
            self.ui.m_canUpdateFlag:removeAllChildren()
            self.ui.m_canUpdateFlag:addChild( self.canUpdateAnim )
            self.canUpdateAnim:setAnimation(0, "animation", true)
        end
    else
        if self.canUpdateAnim == nil then return end
        self.ui.m_canUpdateFlag:removeAllChildren()
        self.canUpdateAnim = nil
    end
end

--[[********************************************************************************************
 * getFacilityDesNode -- 设施描述 视图节点                                                       *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getFacilityDesNode()
    self.facilityUnLockDesNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityUnLockDesView_ui"):create(self.facilityUnLockDesNode, 0)
    self:updateFacilityUnLockDesNode()
    return self.facilityUnLockDesNode
end

--[[********************************************************************************************
 * updateFacilityUnLockDesNode -- 刷新 设施描述 视图节点 的显示内容， 仅数据刷新                      *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:updateFacilityUnLockDesNode()
    local facilityNetData = self.netData.facilityArr[ self.facilitySelectIndex +1 ]
    if facilityNetData ~= nil and self.facilityUnLockDesNode ~= nil and self.facilityUnLockDesNode.ui ~= nil then 
        self.facilityUnLockDesNode.ui.m_level:setString("Lv."..facilityNetData.level)
        local config = ArkhamFactoryController:findFacilityConfigById(facilityNetData.facilityId)
        self.facilityUnLockDesNode.ui.m_title:setString(getLang(config.name))
        self.facilityUnLockDesNode.ui.m_des:setString(getLang(config.desc))
        if config.icon ~= nil then 
            self.facilityUnLockDesNode.ui.m_icon:setSpriteFrame(CCLoadSprite:call("loadResource", config.icon .. ".png")) 
        end

        --处理物品资源数量上限等数据
        local curLevelConfig = self.facilityUpgrade:getLevelConfig(facilityNetData.facilityId, facilityNetData.level)
        if curLevelConfig == nil then 
            self.facilityUnLockDesNode.ui.m_resNode:setVisible(false)
            return
        end
        self.facilityUnLockDesNode.ui.m_resNode:setVisible(true)
        local effectDes = DataController.LuaEffectController:getEffectDescStr(curLevelConfig.attr)
        local des = getLang(effectDes)
        self.facilityUnLockDesNode.ui.m_res:setString(des)

        -- self.facilityUnLockDesNode.ui.m_curDesValue:setString(curLevelConfig.value)
        local m_curDesValueText = "<s 16><c 767676ff>" .. curLevelConfig.value

        local res_num = string.split(curLevelConfig.cost,";")
        local resData = ArkhamFactoryController:getResourceByType(res_num[1])
        self.facilityUnLockDesNode.ui.m_resValue:setString( CC_ITOA_K(tonumber(resData.resourceValue)) .."/".. CC_ITOA_K(tonumber(resData.limit)))
        local sp = tonumber(resData.resourceValue)/ tonumber(resData.limit)
        if sp > 1 then 
            sp = 1
        end
        self.facilityUnLockDesNode.ui.m_valueP:setScaleX(sp)

        if self.m_curDesValue ~= nil and not tolua.isnull(self.m_curDesValue) then 
            if self.m_curDesValue:getParent() then 
                self.m_curDesValue:removeFromParent()
            end
            self.m_curDesValue = nil
        end
        
        local nextLevelConfig = self.facilityUpgrade:getLevelConfig(facilityNetData.facilityId, tonumber(facilityNetData.level)+1)
        if nextLevelConfig == nil then 
            -- self.facilityUnLockDesNode.ui.m_desValue:setVisible(false)

            local m_curDesValue = IFHyperlinkText:call("create",m_curDesValueText, cc.size(450,0),false, true )
            m_curDesValue:setAnchorPoint(cc.p(1, 0.5))
            m_curDesValue:setPosition(450, 12)
            -- m_curDesValue:call("setHorizonRightAlign", true)
            dump(m_curDesValue:getContentSize())
	        self.facilityUnLockDesNode.ui.m_resNode:addChild(m_curDesValue)
            self.m_curDesValue = m_curDesValue
            return
        end
        -- self.facilityUnLockDesNode.ui.m_desValue:setVisible(true)
        -- local nextValue = DataController.LuaEffectController:getEffectFormatStr(nextLevelConfig.attr, nextLevelConfig.value)
        -- self.facilityUnLockDesNode.ui.m_desValue:setString(nextValue)
        -- self.facilityUnLockDesNode.ui.m_desValue:setString(" >> " .. nextLevelConfig.value)

        m_curDesValueText = m_curDesValueText .. "(<c 3FBE51ff>" .. nextLevelConfig.value .. "<c 767676ff>)"
        local m_curDesValue = IFHyperlinkText:call("create",m_curDesValueText, cc.size(450,0),false,true)
        m_curDesValue:setAnchorPoint(cc.p(1,0.5))
        self.facilityUnLockDesNode.ui.m_resNode:addChild(m_curDesValue)
        m_curDesValue:setPosition(450, 12)
        m_curDesValue:call("setHorizonRightAlign", true)
        self.m_curDesValue = m_curDesValue
    end
end

--[[********************************************************************************************
 * getFacilityUpgradeNode -- 获取 设施升级 视图节点                                               *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getFacilityUpgradeNode()
    --设施升级是有上限的，当达到上限，要吧升级按钮禁用
    self.unLockRoomUpgradeNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityRoomUnLockView_ui"):create(self.unLockRoomUpgradeNode, 0)
    CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("52630318")) --52630318=升级

    self.unLockRoomUpgradeNode.ui.onUpgrade = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local function callback(roomId, facilityId, netData)
            self.isDataBack = true
            for key, v in pairs(self.netData.facilityArr) do
                if v.facilityId == facilityId then 
                    self.netData.facilityArr[key] = netData.facility
                    self:updateFacilityUnLockDesNode()
                    self.m_FacilityListNode:reloadData()
                    self:updateFacilityUpgradeNode()
                    self:checkRoomUpdateFlag()
                    if self.unLockRoomUpgradeNode.m_cresponseNode then
                        self.unLockRoomUpgradeNode.m_cresponseNode:onResponse({
                            self.facilityUnLockDesNode.ui.m_level
                        }, true)
                    end
                    return
                end
            end
        end   
        local facilityNetData = self.netData.facilityArr[ self.facilitySelectIndex +1 ]
        if self.facilityNeedFindNext == 0 then
            if not self.isDataBack then
                return -- 避免数据没返回连点
            end
            self.isDataBack = false
            ArkhamFactoryController:reqFacilityLevelUp(self.config.id, facilityNetData.facilityId, callback)
        else
            for i=self.facilitySelectIndex +1, #self.netData.facilityArr do 
                facilityNetData = self.netData.facilityArr[i]
                if self.upgrade:getFacilityLevelLimit(self.netData.room.level) > tonumber(facilityNetData.level) then 
                    --切换到这个设施上
                    gNotifierCenter:trigger(Events.OnFacilityClick, i-1)
                    if self.unLockRoomUpgradeNode.m_cresponseNode then
                        local function callback()
                            self.unLockRoomUpgradeNode.m_cresponseNode:onResponse({}, true)
                        end
                        performWithDelay(self.unLockRoomUpgradeNode.m_cresponseNode, callback, 0.1)
                    end
                    return true
                end
            end
            for i=1, self.facilitySelectIndex do 
                facilityNetData = self.netData.facilityArr[i]
                if self.upgrade:getFacilityLevelLimit(self.netData.room.level) > tonumber(facilityNetData.level) then 
                    --切换到这个设施上
                    gNotifierCenter:trigger(Events.OnFacilityClick, i-1)
                    if self.unLockRoomUpgradeNode.m_cresponseNode then
                        local function callback()
                            self.unLockRoomUpgradeNode.m_cresponseNode:onResponse({}, true)
                        end
                        performWithDelay(self.unLockRoomUpgradeNode.m_cresponseNode, callback, 0.1)
                    end
                    return true
                end
            end
            --没有找到能升级的设施
            self.unLockRoomUpgradeNode.ui.m_upgradeBtn:setEnabled(false)
            -- LuaController:flyHint("", "", getLang("672467"), 0, true) --672467=设施等级达到上限

            self:onShowRoom()
            return false
        end
        return true
    end

    self.unLockRoomUpgradeNode.ui.onAddResClick = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        --弹出资源列表面板，然后里面弹出礼包
        -- local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        -- PopupViewController:addPopupView(view)
        self:call("closeSelf")
        local view = Drequire("game.ArkhamFactory.ResourceView.ArkhamResourceView"):create(self.updateFacilityNeedResType, self.config.areaId)
        PopupViewController:addPopupInView(view)
    end

    self:initCResponseHandler(self.unLockRoomUpgradeNode)

    self:updateFacilityUpgradeNode()
    return self.unLockRoomUpgradeNode
end

--[[********************************************************************************************
 * updateFacilityUpgradeNode -- 刷新 设施升级 视图节点  仅刷新数据                                  *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:updateFacilityUpgradeNode()
    if self.unLockRoomUpgradeNode == nil then return end

    self.ui.m_unLock:setVisible(true)
    self.unLockRoomUpgradeNode.ui.m_upgradeBtn:setEnabled(true)

    local facilityNetData = self.netData.facilityArr[ self.facilitySelectIndex +1 ]
    if self.facilityUpgrade:isMaxLevel( facilityNetData.level ) then 
        --此时是因为房间等级限制，达到了最大级别
        --需求修改，可以点击，通过errorCode -> tips 告知为何不能升级
        -- self.unLockRoomUpgradeNode.ui.m_upgradeBtn:setEnabled(false)
    end

    if self.upgrade:getFacilityLevelLimit(self.netData.room.level) <= tonumber(facilityNetData.level) then 
        CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("672584")) --672584=下一个
        self.unLockRoomUpgradeNode.ui.m_upgradeBtn:setEnabled(true)
        self.facilityNeedFindNext = 1
        if self:checkRoomUpdateFlagNotPostEvent() then
            CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("53110092")) --672584=下一个
        end
    else
        CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("52630318")) --52630318=升级
        self.facilityNeedFindNext = 0
    end
    
    local curLevelConfig = self.facilityUpgrade:getLevelConfig(facilityNetData.facilityId, facilityNetData.level)
    if curLevelConfig == nil then 
        --当前等级为空，证明服务器和本地配置表等级不匹配了，无法显示，直接隐藏掉
        self.ui.m_unLock:setVisible( false )
        return 
    end

    self.unLockRoomUpgradeNode.ui.m_des:setVisible(false)
    self.unLockRoomUpgradeNode.ui.m_desValue:setVisible(false)
    self.unLockRoomUpgradeNode.ui.m_desBg:setVisible(false)

    --先找到下一个等级的，如果下一个等级配置为空，则证明已经到最大等级了
    local nextLevelConfig = self.facilityUpgrade:getLevelConfig(facilityNetData.facilityId, tonumber(facilityNetData.level)+1)
    self.unLockRoomUpgradeNode.ui.m_resNode:setVisible(nextLevelConfig ~= nil)
    if nextLevelConfig == nil then 
        --配置表没有下一等级了，此时当前节点全部都不显示了
        -- self.ui.m_unLock:setVisible( false )

        --需求修改，此时正常显示，但按钮文本变为已满级，按钮禁用
        CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("221094")) --221094=已满级
        self.unLockRoomUpgradeNode.ui.m_upgradeBtn:setEnabled(false)

        local effectDes = DataController.LuaEffectController:getEffectDescStr(curLevelConfig.attr)
        local des = getLang(effectDes) .. DataController.LuaEffectController:getEffectFormatStr(curLevelConfig.attr, curLevelConfig.value)
        self.unLockRoomUpgradeNode.ui.m_des:setString(des)
        self.unLockRoomUpgradeNode.ui.m_desValue:setString("")
        return 
    end

    local effectDes = DataController.LuaEffectController:getEffectDescStr(curLevelConfig.attr)
    local des = getLang(effectDes) .. DataController.LuaEffectController:getEffectFormatStr(curLevelConfig.attr, curLevelConfig.value)
    self.unLockRoomUpgradeNode.ui.m_des:setString(des)
    local nextValue = DataController.LuaEffectController:getEffectFormatStr(nextLevelConfig.attr, nextLevelConfig.value)
    self.unLockRoomUpgradeNode.ui.m_desValue:setString(nextValue)

    --计算升级需要的消耗
    local res_num = string.split(curLevelConfig.cost,";")
    self.updateFacilityNeedResType = res_num[1]
    self.unLockRoomUpgradeNode.ui.m_resIcon:setSpriteFrame(CCLoadSprite:call("loadResource", ArkhamFactoryController:getResourceIconByType(res_num[1])..".png"))
    local curWidth = self.unLockRoomUpgradeNode.ui.m_resIcon:getContentSize().width
    self.unLockRoomUpgradeNode.ui.m_resIcon:setScale(50/curWidth)
    local num = ArkhamFactoryController:getResourceNumByType(res_num[1])
    self.unLockRoomUpgradeNode.ui.m_resNum:setString(CC_ITOA_2K(num).."/"..CC_CMDITOA(tonumber(res_num[2])))
    self.unLockRoomUpgradeNode.m_isNotEnough = tonumber(num) < tonumber(res_num[2])
    if self.unLockRoomUpgradeNode.m_isNotEnough then 
        self.unLockRoomUpgradeNode.ui.m_resNum:setColor(cc.c3b(252, 1, 7))
    else
        self.unLockRoomUpgradeNode.ui.m_resNum:setColor(cc.c3b(255, 255, 255))
    end
end

--[[********************************************************************************************
 * getUnLockNode -- 获取解锁后 解锁区域 部分的实际节点图像                                           *
 *                  设施类型房间 在解锁后，此处展示 房间升级 操作                                     *
 *                                                                                             *
 *=============================================================================================]]
 function FacilityRoomView:getUnLockNode()
    if self.curSelectViewType == 1 then 
        return self:getRoomUpgradeNode()
    end

    return self:getFacilityUpgradeNode()
end

--[[********************************************************************************************
 * getRoomUpgradeNode -- 获取 房间升级 视图节点                                                   *
 *                                                                                             *
 *=============================================================================================]]
function FacilityRoomView:getRoomUpgradeNode()
    --满级就不显示任何解锁的操作内容了
    if self.upgrade:isMaxLevel(self.netData.room.level) then 
        -- self.ui.m_canUpdateFlag:setVisible(false)
        self:setCanUpdateFlagAnim(false)
        return cc.Node:create()
    end

    --不满级，显示升级操作内容
    self.unLockRoomUpgradeNode = cc.Node:create()
    Drequire("game.ArkhamFactory.RoomView.FacilityRoomUnLockView_ui"):create(self.unLockRoomUpgradeNode, 0)
    CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("52630318")) --52630318=升级
    if not self:checkRoomUpdateFlagNotPostEvent() then
        CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("53110093")) --52630318=升级
    end
     
    --房间升级的条件需要加一个，房间升级时需要本房间内全部设施到达目前房间的等级。
    --即每个设施的等级=目前房间等级。这样才能升级
    --目前客户端没做这个处理，由服务器判断

    self.unLockRoomUpgradeNode.ui.onUpgrade = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local function callbackSuccess(roomId, facilityId, netData)
            if self.unLockRoomUpgradeNode.m_cresponseNode then
                self.unLockRoomUpgradeNode.m_cresponseNode:onResponse({}, true)
            end
            if not self:checkRoomUpdateFlagNotPostEvent(facilityId) then
                CCCommonUtilsForLua:setButtonTitle( self.unLockRoomUpgradeNode.ui.m_upgradeBtn, getLang("53110093")) --52630318=升级
            end
            self.isDataBack = true
        end
        local function callbackFail(roomId, facilityId, netData)
            if self.unLockRoomUpgradeNode.m_cresponseNode and not self.unLockRoomUpgradeNode.costNotEnough then
                self.unLockRoomUpgradeNode.m_cresponseNode:onResponse({}, false)
                self:onShowFacility()
            end
            self.isDataBack = true
        end
        if not self:checkRoomUpdateFlagNotPostEvent() then
            self:onShowFacility()
            return
        end
        if not self.isDataBack then
            return -- 避免连点
        end
        self.isDataBack = false
        self.upgrade:Upgrade(callbackSuccess, callbackFail)
    end

    self:initCResponseHandler2(self.unLockRoomUpgradeNode)

    self.unLockRoomUpgradeNode.ui.onAddResClick = function()
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        --弹出资源列表面板，然后里面弹出礼包
        -- local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
        -- PopupViewController:addPopupView(view)
        self:call("closeSelf")
        local view = Drequire("game.ArkhamFactory.ResourceView.ArkhamResourceView"):create(self.updateRoomNeedResType, self.config.areaId)
        PopupViewController:addPopupInView(view)
    end

    self.unLockRoomUpgradeNode.ui.m_des:setVisible(false)
    self.unLockRoomUpgradeNode.ui.m_desValue:setVisible(false)
    self.unLockRoomUpgradeNode.ui.m_desBg:setVisible(false)

    local levelConfig = self.upgrade:getLevelConfig(self.netData.room.level)
    if levelConfig ~= nil then 
        local res_num = string.split(levelConfig.cost,";")
        self.updateRoomNeedResType = res_num[1]
        --m_resIcon 资源icon没处理
        self.unLockRoomUpgradeNode.ui.m_resIcon:setSpriteFrame(CCLoadSprite:call("loadResource", ArkhamFactoryController:getResourceIconByType(res_num[1])..".png"))
        local curWidth = self.unLockRoomUpgradeNode.ui.m_resIcon:getContentSize().width
        self.unLockRoomUpgradeNode.ui.m_resIcon:setScale(50/curWidth)
        local num = ArkhamFactoryController:getResourceNumByType(res_num[1])
        self.unLockRoomUpgradeNode.ui.m_resNum:setString(CC_ITOA_2K(num).."/"..CC_CMDITOA(tonumber(res_num[2])))
        if tonumber(num) < tonumber(res_num[2]) then 
            self.unLockRoomUpgradeNode.costNotEnough = true
            self.unLockRoomUpgradeNode.ui.m_resNum:setColor(cc.c3b(252, 1, 7))
        else
            self.unLockRoomUpgradeNode.costNotEnough = false
            self.unLockRoomUpgradeNode.ui.m_resNum:setColor(cc.c3b(255, 255, 255))
        end
        if PowerCtrl:isOpenUpgradeFlyPower() then
            local config = ArkhamFactoryController:findAreaConfigById(self.config.areaId)
            local areaLevel = ArkhamFactoryController:getAreaLevelById(self.config.areaId)
            if config then
                self.curPower = ArkhamFactoryController:getSingleArkhamPower(config.attr_group, areaLevel)
            end
        end
    end
    
    return  self.unLockRoomUpgradeNode
end

--[[********************************************************************************************
* onCleanup -- onCleanup生命周期                                                               *
*                                                                                             *
*=============================================================================================]]
function FacilityRoomView:onCleanup()
    gNotifierCenter:ignoreName(Events.OnFacilityClick)
end

function FacilityRoomView:initCResponseHandler(node)
    local params = {}
    params.key = "long_press_operation_4"
    params.clickBtn = node.ui.m_upgradeBtn
	params.moduleType = 15
    params.requestFun = function()
        return node.ui:onUpgrade()
    end
    params.canRequest = function()
        return node.ui.m_upgradeBtn:isEnabled() and not node.m_isNotEnough
    end
    node.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(node, params)
    node.ui.m_nodeCresponseParent:addChild(node.m_cresponseNode)
end

function FacilityRoomView:initCResponseHandler2(node)
    local params = {}
    params.key = "long_press_operation_4"
    params.clickBtn = node.ui.m_upgradeBtn
	params.moduleType = 16
    params.requestFun = function()
        node.ui:onUpgrade()
        return true
    end
    params.canRequest = function()
        return node.ui.m_upgradeBtn:isEnabled()
    end
    node.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(node, params)
    node.ui.m_nodeCresponseParent:addChild(node.m_cresponseNode)
end

return FacilityRoomView