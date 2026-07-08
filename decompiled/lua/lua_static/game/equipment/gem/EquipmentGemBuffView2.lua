--[[ 
    装备宝石：宝石图鉴界面
    @author: Awen
    @date: 2020-08-13
 ]]
local EquipmentGemBuffView2 = class("EquipmentGemBuffView2", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemBuffView2.create()
    local view = EquipmentGemBuffView2.new()
    Drequire("game.equipment.gem.EquipmentGemBuffView2_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function EquipmentGemBuffView2:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 101, true)
    CCLoadSprite:call("loadDynamicResourceByName", "EquipmentGemUI_face")
    
    registerTouchHandler(self)

    self.xmlQuality = CCCommonUtilsForLua:getGroupByKey("gembook_quality")
    self.data = {}
    for _,v in pairs(self.xmlQuality or {}) do
        v.parent = self
        table.insert(self.data, v)
    end
    table.sort(self.data, function(a, b)
        return atoi(a.id) < atoi(b.id)
    end)

    self.bottomUp = false
    self:selectTab(1)
    return true
end

function EquipmentGemBuffView2:selectTab(index, force)
    if (index == nil or index == self.tabIndex) and force == nil then
        return
    end

    self.tabIndex = index
    -- 
    if self.data[index].group == nil then
        self.data[index].group = {}
        local groups = string.splitNSep(self.data[index].groupid or "", ";")
        local rewardArray = {}
        for _,v in ipairs(groups or {}) do
            local desc = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"description")
            local param = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"param")
            local gemid = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"gemid")
            local type = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"type")
            local collect_type = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"collect_type")  --1：buff；2：reward奖励
            local reward = CCCommonUtilsForLua:call("getPropByIdGroup","gembook_group",v,"reward")
            local gems = {}
            for _,v in ipairs(string.splitNSep(gemid, ";") or {}) do
                table.insert(gems, {id = v})
            end
            table.insert(self.data[index].group, {
                id = v,
                desc = desc,
                param = param,
                gems = gems,
                type = type,
                collect_type = collect_type,
                reward = reward,
            })
            if string.isNilOrEmpty(reward) == false then
                if rewardArray[reward] == nil then
                    rewardArray[reward] = 1
                end
            end
        end
        if table.isNilOrEmpty(rewardArray) == false then
            local rewardIds = {}
            for k,v in pairs(rewardArray or {}) do
                table.insert(rewardIds, k)
            end
            GlobalData:call("shared"):call("requestMultiRewardData", rewardIds)
        end
    end
    local activeCount = 0
    if table.isNilOrEmpty(self.data[index].group) == false then
        for _,v in ipairs(self.data[index].group or {}) do
            local process = 0
            for _,vv in ipairs(v.gems or {}) do
                local active = EquipmentGemController:checkGemInBook(vv.id)
                if active then
                    process = process + 1
                    vv.active = true
                end
            end
            v.process = process
            activeCount = activeCount + process
        end

        -- 可领取的 > 未集齐的宝箱 > 未集齐的buff > 激活buff的 > 已领取的
        table.sort(self.data[index].group, function(a, b)
            if a == nil or b == nil then
                return false
            end

            local a_reward = atoi(EquipmentGemController:getGemGroupInfo(a.id)) -- -1:buff类型 0:不能领奖 1:可以领奖 2:已领奖
            local b_reward = atoi(EquipmentGemController:getGemGroupInfo(b.id))
            if a_reward < 0 and b_reward < 0 then   --都是buff类型
                local a_gemSize = #a.gems
                local b_gemSize = #b.gems
                local a_active = atoi(a.process) >= a_gemSize
                local b_active = atoi(b.process) >= b_gemSize
                if a_active ~= b_active then
                    return a_active == false
                else
                    return atoi(a.id) < atoi(b.id)
                end
            elseif a_reward >= 0 and b_reward >= 0 then --都是奖励类型
                if a_reward == b_reward then
                    return atoi(a.id) < atoi(b.id)
                end

                if a_reward == 1 or b_reward == 1 then
                    return a_reward == 1
                else
                    return a_reward < b_reward
                end
            else
                return a_reward >= 0 and a_reward < 2
            end
            
            return false
        end)
    end
    -- 
    if self.data[index].tab2 == nil then
        self.data[index].tab2 = {}
        local description1 = string.splitNSep(self.data[index].description1 or "", ";")
        local description2 = string.splitNSep(self.data[index].description2 or "", ";")
        local param = string.splitNSep(self.data[index].param or "", ";")
        local points = string.splitNSep(self.data[index].points or "", ";")
        local type = string.splitNSep(self.data[index].type or "", ";")
        for i = 1, #description1 do
            table.insert(self.data[index].tab2, {
                desc1 = description1[i], 
                desc2 = description2[i], 
                param = param[i], 
                points = atoi(points[i]),
                type = type[i],
            })
        end
    end
    for _,v in ipairs(self.data[index].tab2 or {}) do
        v.activeCount = activeCount
    end

    if self.notReqBuff then
        local buffQuality, buffGroup = EquipmentGemController:getGemBuff()
        if buffQuality and buffGroup then
            local xmlGroup = CCCommonUtilsForLua:getGroupByKey("gembook_group")
            for _,v in pairs(buffGroup or {}) do
                if xmlGroup[v] then
                    xmlGroup[v].active = true
                end
            end
            for k,v in pairs(buffQuality or {}) do
                self.xmlQuality[k].score = atoi(v)
            end
            
            local buffTemp = {}
            for _,v in pairs(xmlGroup or {}) do
                if atoi(v.collect_type) == 1 then   -- 奖励类型。1：buff；2：reward奖励
                    if buffTemp[v.description2] == nil then
                        buffTemp[v.description2] = {}
                        buffTemp[v.description2].desc = v.description2
                        buffTemp[v.description2].type = v.type
                        buffTemp[v.description2].num = 0
                        buffTemp[v.description2].max = 0
                    end
                    local param = atoi(v.param)
                    buffTemp[v.description2].max = buffTemp[v.description2].max + param
                    if v.active then
                        buffTemp[v.description2].num = buffTemp[v.description2].num + param
                    end
                end
            end
            for _,v in pairs(self.xmlQuality or {}) do
                local description3 = string.splitNSep(v.description3, ";")
                local type = string.splitNSep(v.type, ";")
                local param = string.splitNSep(v.param, ";")
                local points = string.splitNSep(v.points, ";")
                for ii,vv in ipairs(description3 or {}) do
                    if buffTemp[vv] == nil then
                        buffTemp[vv] = {}
                        buffTemp[vv].desc = vv
                        buffTemp[vv].type = type[ii]
                        buffTemp[vv].num = 0
                        buffTemp[vv].max = 0
                    end
                    local param = atoi(param[ii])
                    buffTemp[vv].max = buffTemp[vv].max + param
                    if v.score then
                        if v.score >= atoi(points[ii]) then
                            buffTemp[vv].num = buffTemp[vv].num + param
                        end
                    end
                end
            end
            --

            local buffData = {}
            for k,v in pairs(buffTemp or {}) do
                table.insert(buffData, v)
            end
            table.sort(buffData, function(a, b)
                return atoi(a.type) > atoi(b.type)
            end)
            self.ui:setTableViewDataSource("m_buffTableView", buffData)
        end
    end

    local offset = self.ui.m_tabTableView:getContentOffset()
    self.ui:setTableViewDataSource("m_tabTableView", self.data)
    self.ui.m_tabTableView:setContentOffset(ccp(offset.x, 0))
    self.ui:setTableViewDataSource("m_tab2TableView", self.data[index].tab2)
    self.ui:setTableViewDataSource("m_tableView", self.data[index].group)

    if force == nil then
        if self.notReqBuff then
            require("game.equipment.gem.EquipmentGemCommand").reqBook(self.data[index].id, false)
        else
            self.notReqBuff = true
            require("game.equipment.gem.EquipmentGemCommand").reqBook(self.data[index].id, true)
        end
    end
end

function EquipmentGemBuffView2:refreshView()
    self:selectTab(self.tabIndex, true)
end

function EquipmentGemBuffView2:refreshRedPoint()
    local qualityId = self.data[self.tabIndex].id
    if EquipmentGemController:getQualityRedPoint(qualityId) > 0 then
        for _,v in ipairs(self.data[self.tabIndex].group or {}) do
            if atoi(EquipmentGemController:getGemGroupInfo(v.id)) == 1 then
                return
            end
        end
        EquipmentGemController:setQualityRedPoint(qualityId, 0)
        CCSafeNotificationCenter:postNotification("EquipmentGemBuffTabCell:refreshView")
    end

    if EquipmentGemController:hasQualityRedPoint() == false then
        EquipmentGemController.RedPoint = 0
    end
end

function EquipmentGemBuffView2:onEnter()
    self:setTitleName(getLang("221292"))    --221292=图鉴
    self:call("showCloseBtn", true)

    registerScriptObserver(self, self.refreshView, "EquipmentGemBuffView2:refreshView")
    registerScriptObserver(self, self.refreshRedPoint, "EquipmentGemBuffView2:refreshRedPoint")
end

function EquipmentGemBuffView2:onExit()
    unregisterScriptObserver(self, "EquipmentGemBuffView2:refreshView")
    unregisterScriptObserver(self, "EquipmentGemBuffView2:refreshRedPoint")
end

function EquipmentGemBuffView2:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBuffTitle, x, y) then
        self.touchX = x
        self.touchY = y
        return true
    end

    return false
end

function EquipmentGemBuffView2:onTouchMoved(x, y)
end

function EquipmentGemBuffView2:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBuffTitle, x, y) then
        if ccpDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) < 10 then
            self.ui.m_nodeBottom:stopAllActions()
            self.ui.m_sprArrowLeft:stopAllActions()
            self.ui.m_sprArrowRight:stopAllActions()

            self.bottomUp = not self.bottomUp

            local offset
            local arrowLeftRotation
            local arrowRightRotation
            local arrowY
            local buffTableY
            local buffTableHeight
            if self.bottomUp then
                offset = 300
                arrowLeftRotation = 90
                arrowRightRotation = 90
                arrowY = 230
                buffTableY = -290
                buffTableHeight = 445
            else
                offset = 0
                arrowLeftRotation = 270
                arrowRightRotation = -90
                arrowY = 222
                buffTableY = 10
                buffTableHeight = 145
            end

            local toPos = cc.p(0, offset)
            self.ui.m_nodeBottom:runAction(cc.MoveTo:create(0.3, toPos))

            self.ui.m_sprArrowLeft:runAction(
                cc.Sequence:create(cc.Spawn:create(
                    cc.RotateTo:create(0.3, arrowLeftRotation),
                    cc.MoveTo:create(0.3, ccp(63, arrowY))
                ))
            )
            self.ui.m_sprArrowRight:runAction(
                cc.Sequence:create(cc.Spawn:create(
                    cc.RotateTo:create(0.3, arrowRightRotation),
                    cc.MoveTo:create(0.3, ccp(577, arrowY))
                ))
            )

            self.ui.m_buffTableView:setViewSize(cc.size(600, buffTableHeight))
            self.ui.m_buffTableView:reloadData()
            self.ui.m_buffTableView:setPositionY(buffTableY)
        end
    end
end

return EquipmentGemBuffView2