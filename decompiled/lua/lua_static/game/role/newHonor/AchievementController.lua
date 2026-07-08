-- @Author: yanwei
-- @Date: 2021-01-07 10:43:58
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-19 16:47:11
-- 扩充c++的类
AchievementController = AchievementController or {}

----------消息-----------------
local AchieveUnLockCmd = class('AchieveUnLockCmd', LuaCommandBase)
--id（String）成就id
function AchieveUnLockCmd.create(id)
    -- achieve.unlock
    local cmd = AchieveUnLockCmd.new()
    cmd:initWithName("achieve.unlock")
    cmd:putParam('id', CCString:create(id))
    cmd:send()
end
function AchieveUnLockCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local control = AchievementController:getInstance()
    control:call('updateAchievement1', params:objectForKey('achievement'), true)
    --683151=可以开始该成就任务拉！
    LuaController:flyHint("","",getLang("683151"))
	return true
end

function AchievementController:reqAchieveUnLock(id)
    local cmd = AchieveUnLockCmd.create(id)
end

local AchieveStageRewardCmd = class('AchieveStageRewardCmd', LuaCommandBase)
--typePage（int）分组   stage（int）阶段数
function AchieveStageRewardCmd.create(typePage, stage)
    -- achieve.stageReward
    local cmd = AchieveStageRewardCmd.new()
    cmd:initWithName("achieve.stageReward")
    typePage = tonumber(typePage)
    cmd:putParam('typePage', CCInteger:create(typePage))
    cmd:putParam('stage', CCInteger:create(stage))
    cmd.typePage = typePage
    cmd:send()
end

function AchieveStageRewardCmd:handleReceive( dict )
	local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local control = AchievementController:getInstance()
    --修改c++数据
    local stageRewardInfo = control:getProperty('m_stageRewardInfo')
    local key = 'receiveRewardStages'
    for k,v in pairs(stageRewardInfo) do
        if k == self.typePage then
            v:setObject(params:objectForKey(key), key)
            break
        end
    end
    --奖励
    if tbl.rewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end
    postNotification(MessageType.MSG_ACHIEVEMENT_STAGEREWARD, params)
	return true
end

function AchievementController:reqAchieveStageReward(typePage, stage)
    AchieveStageRewardCmd.create(typePage, stage)
end

function AchievementController:reqMedalSave(medalId, index)
    -- 印记槽位置 不传 有空位加空位 没有空位默认替换第一个（兼容旧版本）
    local params = {}
    table.insert(params, {'medal', CCString:create(medalId)})
    if index then
        index = tonumber(index)
        table.insert(params, {'index', CCInteger:create(index)})
    end
    utils.requestServer( 'medal.save', params, nil, function ( tbl )
        index = tonumber(tbl.index or 0)
        if index == 0 then
            --兼容c++代码
            GlobalData:call("shared"):setProperty("medalid", medalId)
        end
        self:setMedalByIdx(medalId, index)
        gNotifierCenter:trigger(Events.AchievementMedalSave, medalId)
	end )
end

function AchievementController:reqMedalUnLocking()
    -- 解锁
    utils.requestServer( 'medal.unLocking', {}, nil, function ( tbl )
        local index = tonumber(tbl.index)
        self.m_medalFrameNum = tonumber(tbl.medalFrameNum)
        self.m_nextDeductGold = tonumber(tbl.nextDeductGold)
        gNotifierCenter:trigger(Events.AchievementMedalUnLocking, index)
	end )
end

-----------消息结束--------------

function AchievementController:getInstance()
    return AchievementController:call("getInstance")
end

function AchievementController:purge( ... )
    self.m_achievementConfig = nil
    self.typePageConfig = nil
end

function AchievementController:getConfig()
    -- 初始化配置
    if not self.m_achievementConfig then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('achievement')
        self.m_maxSeriesLevel = {} --每个任务最大等级
        self.m_achievementConfig = {}
        for k,v in pairs(xmlData) do
            local id = v.id
            self.m_achievementConfig[id] = v

            local series = v.series
            local level = tonumber(v.level) or 0
            self.m_maxSeriesLevel[series] = math.max(self.m_maxSeriesLevel[series] or 0, level)
        end
    end
    return self.m_achievementConfig, self.m_maxSeriesLevel
end

function AchievementController:getPageConfig()
    -- 任务分组数据的配置
    if not self.typePageConfig then
        self.typePageConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('achievement_type')
        for k,v in pairs(xmlData) do
            self.typePageConfig[k] = v
        end
    end
    return self.typePageConfig
end

function AchievementController:getAchieveConfigById(id)
    -- 根据成就id获取成就配置
    local achievementConfig = self:getConfig()
    return achievementConfig[tostring(id)]
end

function AchievementController:getInfos()
    --当前的成就数据
    local infos = AchievementController:call("getInstance"):toTable("m_infos")
    infos = infos["m_infos"]
    return infos
end

function AchievementController:getInfosC()
    --当前的成就数据 C++对象
    return AchievementController:call("getInstance"):getProperty("m_infos")
end

function AchievementController:getAllAchievement()
    --所有的成就id（数组）
    local infos = self:getInfos()
    local res = {}
    for k,v in pairs(infos) do
        table.insert(res, k)
    end
    return res
end

function AchievementController:checkVisibleAchievement(data)
    -- 可见的成就
    local infos = self:getInfos()
    local res = {}
    local now = GlobalData:call("getTimeStamp")
    for i, v in ipairs(data) do
        local info = infos[v]
        if info and info:getProperty('isVisible') and now>info:getProperty("start") and now<info:getProperty("end") then
            table.insert(res, v)
        end
    end
    return res
end

function AchievementController:sortPageData(pages)
    --页签数据排序
    local infos = self:getInfos()
    local function getSortOrder(info)
        --可领奖-可解锁-进行中-未解锁-已满级-id
        -- -1初始化 0normal 1完成 2已领奖
        local state = info:getProperty("state")
        -- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
        local lockState = info:getProperty('lockState')

        local order = 0
        if lockState == 0 and state == 1 then
            order = 10
        end
        if lockState == 2 then
            order = 9
        end
        if lockState == 0 and state == 0 then
            order = 8
        end
        if lockState == 1 then
            order = 7
        end
        if state == 2 then
            order = 6
        end
        return order
    end
    for k,v in pairs(pages) do
        table.sort(v, function(a1, b1)
            --可领奖-可解锁-进行中-未解锁-已满级-id
            local info1 = infos[a1]
            local info2 = infos[b1]

            local order1 = getSortOrder(info1)
            local order2 = getSortOrder(info2)
            Dprint(order1, order2)
            if order1 ~= order2 then
                return order1>order2
            end
            return tonumber(info1:getProperty('currentItemId'))<tonumber(info2:getProperty('currentItemId'))
            
        end)
    end
end

function AchievementController:getAchievementPagesDataVisible()
    -- 几大类数据 根据typePage来分组
    local visibles = self:call('getVisbleAchievement')
    local infos = self:getInfos()
    local count = visibles:count()
    local pages = {}--{page = {series, series}}存series
    for i = 0, count - 1, 1 do
        local id = visibles:objectAtIndex(i):getCString()
        local info = infos[id]
        if info then
            local page = info:getProperty('typePage')
            pages[page] = pages[page] or {}
            table.insert(pages[page], id)
        end
    end
    self:sortPageData(pages)
    return pages
end

function AchievementController:getAchievementPagesData()
    -- 几大类数据 根据typePage来分组
    local infos = self:getInfos()
    local pages = {}--{page = {series, series}}存series
    for k,v in pairs(infos) do
        local id = k
        local info = v
        if info then
            local page = info:getProperty('typePage')
            pages[page] = pages[page] or {}
            table.insert(pages[page], id)
        end
    end
    self:sortPageData(pages)
    return pages
end

function AchievementController:getProgressByPageData(data)
    -- 获取一页的进度
    local config, maxSeriesLevel = self:getConfig()
    local infos = self:getInfos()
    local now = 0
    local max = 0
    local redNum = 0
    for i, v in ipairs(data) do
        local series = v
        local info = infos[v]
        if info then
            -- -1初始化 0normal 1完成 2已领奖
            local state = info:getProperty('state')
            local showOrder = info:getProperty('showOrder')
            -- 0 已解锁 1 未解锁 不满足条件 2 未解锁 满足条件
	        local lockState = info:getProperty('lockState')
            if (state ~= 2) then
                showOrder = showOrder - 1
            end
            if state == 1 then
                redNum = redNum+1
            elseif lockState == 2 then
                redNum = redNum+1
            end
            now = now + showOrder
        end
        max = max+maxSeriesLevel[series]
    end
    return now, max, redNum
end

function AchievementController:getTypePages()
    -- page列表
    local pageConfig = self:getPageConfig()
    local pages = {}
    for k,v in pairs(pageConfig) do
        table.insert(pages, v)
    end
    table.sort(pages, function (a, b)
        return tonumber(a.order)<tonumber(b.order)
    end)
    local pageData = self:getAchievementPagesData()
    local res = {}
    for i,v in ipairs(pages) do
        res[i] = {}
        local one = res[i]
        --配置
        one.config = v
        if tonumber(v.unlock)>0 then
            local type_page = tonumber(v.type_page)
            local data = pageData[type_page] or {}
            --数据
            one.data = data
            --进度
            local now, max, redNum = self:getProgressByPageData(data)
            one.nowProgress = now
            one.maxProgress = max
            one.redNum = redNum
        else
            --未开放
            one.nowProgress = 0
            one.maxProgress = 0
        end
    end
    return res
end

function AchievementController:getStageRewardByPage(type_page, pageData)
    -- 根据任务页获取阶段奖励
    local stageRewardInfo = self:getProperty('m_stageRewardInfo')
    local info = stageRewardInfo[tonumber(type_page)]
    if info then
        info = dictToLuaTable(info)
        -- receiveRewardStages：已领取奖励阶段 如：5;10;15;20
        --  rewards：所有奖励id 200361;200361;200363;200363;200364  (String)
        --  stages：所有阶段 10;20;50;100;200  (String)
        local receiveRewardStages = info.receiveRewardStages
        receiveRewardStages = string.split(receiveRewardStages, ';')
        local receiveTbl = {}
        for _,v in ipairs(receiveRewardStages) do
            if not string.isNilOrEmpty(v) then
                receiveTbl[v] = true
            end
        end
        local rewards = info.rewards
        rewards = string.split(rewards, ';')
        local stages = info.stages
        stages = string.split(stages, ';')
        local nowProgress = self:getProgressByPageData(pageData)
        local _precessData = {}
        for i,v in ipairs(stages) do
            local _state = '2'
            if receiveTbl[v] then
                _state = '1'
            end
            if nowProgress<tonumber(v) then
                _state = '0'
            end
            local _top = tonumber(v)
            local _bottom = 0
            if i>1 then
                _bottom = stages[i-1]
                _bottom = tonumber(_bottom)
            end
            GlobalData:call("checkAndRequestRewardData", rewards[i])
            _precessData[i] = {
                reward = rewards[i], 
                state = _state, --0,不可领，灰色；1,已领取；2,可领取，金色
                target = _top, --top
                bottom = _bottom, --bottom
                curPro = nowProgress, --当前值
            }
        end
        return _precessData
    end
end

function AchievementController:getEquipmentMedalOld()
    -- 已装备的Medal
    local medalId = GlobalData:call("shared"):getProperty("medalid")
    return {
        {medal = medalId, open = true},
        {medal = '', open = false},
        {medal = '', open = false},
    }
end

function AchievementController:getMyMedalInfos()
    local medalInfos = AchievementController:call("getInstance"):toTable("m_myMedalInfos")
    medalInfos = medalInfos["m_myMedalInfos"]
    return medalInfos
end

--印记
function AchievementController:getMedalData()
    -- 印记列表
    local medalList = arrayToLuaTable(self:call('getMyMedalInfo'))
    local medalInfos = self:getMyMedalInfos()
    --排序 已获得 未获得
    table.sort(medalList, function(a, b)
        local medalInfo1 = medalInfos[a]
        local medalInfo2 = medalInfos[b]
        local hasGet1 = medalInfo1:getProperty("hasGet")
        if hasGet1 then
            hasGet1 = 1
        else
            hasGet1 = 0
        end
        local hasGet2 = medalInfo2:getProperty("hasGet")
        if hasGet2 then
            hasGet2 = 1
        else
            hasGet2 = 0
        end
        if hasGet1 ~= hasGet2 then
            return hasGet1>hasGet2
        end
        return tonumber(medalInfo1:getProperty('medalId'))>tonumber(medalInfo2:getProperty('medalId'))
    end)
    -- 3个一组
    local res = {}
    for i, v in ipairs(medalList) do
        local row = math.floor((i-1)/3)+1
        local col = (i-1)%3+1
        res[row] = res[row] or {}
        res[row][col] = v
    end
    return res, medalList
end

-- 印记解锁
function AchievementController:parseLoginData(dict)
    -- 解析login.other
    if dict:objectForKey('unLockMedal') then
        -- 金币解锁的印记id 用分号隔开
        self.m_unLockMedal = dict:valueForKey('unLockMedal'):getCString()
        self.m_unLockMedal = string.split(self.m_unLockMedal, ';')
    end
    local dict_medalFrameNum = dict:objectForKey('medalFrameNum')
    if dict_medalFrameNum then
        --金币解锁的印记槽解锁数量
        self.m_medalFrameNum = tolua.cast(dict_medalFrameNum, "CCString")
	    self.m_medalFrameNum = self.m_medalFrameNum:intValue()
    end
    local dict_nextDeductGold = dict:objectForKey('nextDeductGold')
    if dict_nextDeductGold then
        -- 下一个解锁印记需要的金币数 没有可解锁的 不返回
        self.m_nextDeductGold = tolua.cast(dict_nextDeductGold, "CCString")
	    self.m_nextDeductGold = self.m_nextDeductGold:intValue()
    end
    local dict_medalMaxNum = dict:objectForKey('maxUnLockNum')
    if dict_medalMaxNum then
        -- 槽位数量
        self.m_medalMaxNum = tolua.cast(dict_medalMaxNum, "CCString")
	    self.m_medalMaxNum = self.m_medalMaxNum:intValue()
    end
end

function AchievementController:getUnLockMedal()
    -- 已经装备的印记
    return self.m_unLockMedal or {}
end

function AchievementController:getMedalFrameNum()
    -- 金币解锁的印记个数
    return self.m_medalFrameNum or 0
end

function AchievementController:getNextDeductGold()
    -- 解锁需要的金币
    return self.m_nextDeductGold or 0
end

function AchievementController:setMedalByIdx(medalId, idx)
    -- 设置我展示的印记
    local unLockMedal = self:getUnLockMedal()
    idx = tonumber(idx)
    unLockMedal[idx] = medalId
end

function AchievementController:getEquipmentMedal()
    -- 穿戴列表列表
    local maxNum = self.m_medalMaxNum or 0
    local res = {}
    local medalId = GlobalData:call("shared"):getProperty("medalid")
    table.insert(res, {medal = medalId, open = true})
    if not isFunOpenByKey("new_medal") then
        self.m_medalMaxNum = 0
        return res
    end

    local unLockMedal = self:getUnLockMedal() -- 从第二个开始
    local medalFrameNum = self:getMedalFrameNum() -- 已解锁个数
    local nextDeductGold = self:getNextDeductGold() -- 解锁需要花费的金币
    local firstLock = true
    for i = 1, maxNum do
        medalId = unLockMedal[i] or ''
        local params = {medal = medalId, open = i<=medalFrameNum}
        table.insert(res, params)
        if not params.open and firstLock then
            params.gold = nextDeductGold
            firstLock = false
        end
    end
    return res
end

function AchievementController:getEquipmentMedalWear()
    -- 展示的印记
    local list = self:getEquipmentMedal()
    local res = {}
    local resMap = {}
    for i,v in ipairs(list) do
        if not string.isNilOrEmpty(v.medal) then
            table.insert(res, v)
            resMap[v.medal] = v
        end
    end
    return res, resMap
end

function AchievementController:canShowChangeView()
    -- 是否展示更换界面
    local list = self:getEquipmentMedal()
    if #list<=1 then
        return false, 0
    end
    local openNum = 0
    for i,v in ipairs(list) do
        if v.open then
            if string.isNilOrEmpty(v.medal) then
                return false, i
            end
            openNum = openNum + 1
        end
    end
    if openNum<=1 then
        return false, 0
    end
    return true
end

function AchievementController:getEquipmentMedalUnlock()
    -- 穿戴列表中解锁的个数
    local list = self:getEquipmentMedal()
    local res = {}
    for i,v in ipairs(list) do
        if v.open then
            table.insert(res, v)
        end
    end
    return res
end

function AchievementController:getOtherEquipmentMedal(unLockMedal)
    -- 其他人穿戴的印记
    unLockMedal = string.split(unLockMedal, ';')
    local res = {}
    for i = 1, #unLockMedal do
        medalId = unLockMedal[i] or ''
        if not string.isNilOrEmpty(medalId) then
            local params = {medal = medalId, open = true}
            table.insert(res, params)
        end
    end
    return res
end

function AchievementController:dealFireEvent(name, dict)
    -- 处理c++调用
    if name == 'createNewMedalNode' then
        local parentNode = dict:objectForKey('parentNode')
        local unLockMedal = dict:valueForKey('unLockMedal'):getCString()
        local view = Drequire('game.role.newHonor.MedalShowView'):create(unLockMedal)
        parentNode:addChild(view)
    end
end

function AchievementController:jumpMedalListView(medalIndex)
    -- 跳转到印记列表
    self:setClickMedalIndex(medalIndex)
    local view = Drequire('game.role.newHonor.MedalList'):create()
    PopupViewController:addPopupInView(view)
end

function AchievementController:getClickMedalIndex()
    return self.m_clickMedalIndex or 0
end

function AchievementController:setClickMedalIndex(medalIndex)
    self.m_clickMedalIndex = medalIndex or 0
end

return AchievementController