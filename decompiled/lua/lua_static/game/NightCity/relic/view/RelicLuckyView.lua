-- @Author: yanwei
-- @Date: 2022-02-25 17:24:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 17:24:35
-- 抽卡界面
local RelicLuckyView = class('RelicLuckyView', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RelicLuckyCell = class('RelicLuckyCell', CCTableViewCell)
local RelicLuckyRwdCell = class('RelicLuckyRwdCell', CCTableViewCell)
local RelicLuckyRollCell = class('RelicLuckyRollCell', cc.Node)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')
local ShopMallController = require("game.shop.ShopMallController")

function RelicLuckyView:create(conSize)
    CCLoadSprite:call("loadDynamicResourceByName", "relicItemBig_face")
    CCLoadSprite:call("loadDynamicResourceByName", "relicItemBig2_face")
    local view = RelicLuckyView.new()
    CCBLoadFile('RelicLuckyView', view, conSize)
    view:initView()
    return view
end

function RelicLuckyView:initView()
    -- body
    registerNodeEventHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_rwdList = {} --本期圣物
    self.m_dataList = {} --中间cell
    self.m_maxScore = self.configModel:getDataConfigByKey('k5') -- 最大分数
    self.m_itemId = self.configModel:getDataConfigByKey('k10') --道具id
    self.m_extItems = self.configModel:getDataConfigByKey('k6') --1代表不锁定消耗，锁住额外消耗
    self.m_maxScore = tonumber(self.m_maxScore) or 1
    self.m_rwdTableView = Utils.createTableView({parent = self.m_nodeRwdList, owner = self, direction = cc.SCROLLVIEW_DIRECTION_HORIZONTAL})
    self:initScrollView()

    self.m_lblFooter:setString(getLang('52376382'))--52376382=幸运积分
    self.m_lblRwd:setString(getLang('52376515')) --52376515=本期珍宝
    self.m_lblDesc:setString(getLang('52376383')) --52376383=转动
end

function RelicLuckyView:initScrollView()
    -- body
    self.m_luckCells = {}
    local node = cc.Node:create()
    local height = 0
    for i = 1, 5 do
        local cell = RelicLuckyCell:create(i)
        height = height-cell:getContentSize().height
        node:addChild(cell)
        cell:setPositionY(height)
        table.insert(self.m_luckCells, cell)
    end
    self.m_nodeList:addChild(node)
    node:setPositionY(-height)
end

function RelicLuckyView:updateView()
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqGetLuckInfo()
    
end

function RelicLuckyView:updateViewUI()
    -- top
    local relicIds = self.m_lucyInfo.relicIds or ''
    relicIds = string.split(relicIds, ';')
    self.m_rwdList = relicIds
    self.m_rwdTableView:reloadData()
    self:startCutDown()
    -- center
    self:refreshCenter()
    --bottom
    self:refreshScore()
    self:refreshItem()
end

function RelicLuckyView:refreshCenter()
    -- 中间列表
    self.m_dataList = self.m_lucyInfo.relicDraws or {}
    for i,v in ipairs(self.m_luckCells) do
        v:refreshCell(self.m_dataList[i], i, self.m_rwdList)
    end
    self.m_normalBtn:setEnabled(true)
end

function RelicLuckyView:refreshScore(ani)
    -- 积分
    local show = function ()
        local now = tonumber(self.m_lucyInfo.luckNum) or 0
        self.m_lblBoxNow:setString(now)
        self.m_lblBoxMeddle:setString('/')
        self.m_lblBoxSum:setString(self.m_maxScore)
        local progress = math.min(now/self.m_maxScore, 1)
        self.m_progress:setScaleX(progress)
        if now>=self.m_maxScore then
            -- 可领取
        end
    end
    if ani then
        local startPos = self.m_luckyEffect:getParent():convertToWorldSpace(cc.p(self.m_luckyEffect:getPosition()))
        startPos = self.m_nodeEffect:convertToNodeSpace(startPos)
        local endPos = self.m_nodeBox:getParent():convertToWorldSpace(cc.p(self.m_nodeBox:getPosition()))
        endPos = self.m_nodeEffect:convertToNodeSpace(endPos)
        RelicBase:playMoveAction({parent = self.m_nodeEffect, startPos = startPos, endPos = endPos, callback = show})
    else
        show()
    end
end

function RelicLuckyView:refreshItem()
    -- 道具
    local _count, itemInfo = Utils.getItemNum(self.m_itemId)
    local now_count = self:getExtItemNum()
    self.m_itemCount = _count
    self.m_itemNeedCount = now_count
    self.m_lblLeft:setString(CC_ITOA_2K(_count)..'/'..CC_CMDITOA(now_count))
    local color = cc.WHITE
    if now_count>_count then
        color = cc.RED
    end
    self.m_lblLeft:setColor(color)
    self.m_nodeIcon:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.m_nodeIcon, cc.size(36, 36))
    self.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
end

function RelicLuckyView:getExtItemNum()
    -- 额外消耗数量
    local relicDraws = self.m_lucyInfo.relicDraws or {}
    local num = 1
    for i,v in ipairs(relicDraws) do
        if v.lock == '1' then
            num = num+1
        end
    end
    local count = self.m_extItems[num]
    count = tonumber(count or 1)
    return count
end

function RelicLuckyView:startCutDown()
    --刷新
    self:stopCutDown()
    self:updateCutDown()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
end

function RelicLuckyView:updateCutDown(time)
    -- 刷新倒计时
	local updateTime = atoi(self.m_lucyInfo.endTime)/1000
	local nowTime = getTimeStamp()
	if nowTime >= updateTime then
		--结束
		self:stopCutDown()
		local cmdManager = self.control:getCmdManager()
        cmdManager:reqGetLuckInfo()
	else
		local leftTime = updateTime - nowTime
		local _stamp = format_time(leftTime)
		self.m_lblTime:setString(getLang('167550')..':'.._stamp)--167550=下次刷新
	end
end

function RelicLuckyView:playLuckyEffect(callback)
    -- 播放锁定协议
    local spine = Utils.createSpine('relicLucky_face', nil, 'sk_relicLucky_face')
    if spine then
        local function spineEventComplete(event)
            spine:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
            spine:removeFromParent()
            if callback then
                callback()
            end
        end
        spine:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)
        spine:setAnimation(0, "HC", false)
        self.m_luckyEffect:addChild(spine)
    else
        if callback then
            callback()
        end
    end
end

function RelicLuckyView:stopCutDown( ... )
	-- 停止计时器
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function RelicLuckyView:cellSizeForTable(tab, idx)
    -- body
    return 100, 80
end

function RelicLuckyView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = RelicLuckyRwdCell:create()
    end
    cell:refreshCell(self.m_rwdList[idx+1], idx)

    return cell
end

function RelicLuckyView:numberOfCellsInTableView(tab)
    return #self.m_rwdList
end

function RelicLuckyView:onClickBoxFree()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicLuckySelect'):create()
    PopupViewController:addPopupView(view)
end

function RelicLuckyView:onClickGet()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local ticketType = ShopMallController.getTicketType().RelicLuckyTicket
    ShopMallController.showBuyTicketView(ticketType)
end

function RelicLuckyView:onClickNormal()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 转动
    if self.m_itemNeedCount>self.m_itemCount then
        LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
        return
    end
    self.m_normalBtn:setEnabled(false)
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqLuckDraw(1)
end

function RelicLuckyView:onGetLuckInfo(tbl)
    -- 抽卡信息
    self.m_lucyInfo = self.relicModel:getRelicLuckInfo()
    self:updateViewUI()
end

function RelicLuckyView:onLuckDraw(tbl)
    -- 抽卡
    self.m_lucyInfo = self.relicModel:getRelicLuckInfo()
    self.m_dataList = self.m_lucyInfo.relicDraws or {}
    local list = tbl.relicRwdDraws
    if table.isNilOrEmpty(list) then
        list = self.m_dataList
    end
    local count = 0
    local function drawEnd()
        count = count+1
        if count>= #self.m_luckCells then
            -- refreshUI
            self:refreshScore(true)
            self:refreshItem()
            if not table.isNilOrEmpty(tbl.relicRwdDraws) then
                --reward
                self:playLuckyEffect(function ()
                    local view = Drequire('game.NightCity.relic.common.RelicReward'):create({relicList = tbl.relicList, rewards = tbl.rewards})
                    PopupViewController:addPopupView(view)
                    self:refreshCenter()
                end)
            else
                self.m_normalBtn:setEnabled(true)
            end
        end
    end
    --转动的顺序
    local sortList = {3,4,5,1,2}
    for i,v in ipairs(sortList) do
        local idx = v
        self.m_luckCells[idx]:startPlay(i, list[idx], drawEnd)
    end
end

function RelicLuckyView:onLocking(tbl)
    -- 锁定 刷新抽卡金币
    local index = tbl.index
    local i = tonumber(index)+1
    local cell = self.m_luckCells[i]
    if cell then
        cell:refreshCell(self.m_dataList[i], i, self.m_rwdList)
    end
    self:refreshItem()
end

function RelicLuckyView:onExchangeRelic(tbl)
    -- 积分兑换
    self:refreshScore()
    --reward
    local view = Drequire('game.NightCity.relic.common.RelicReward'):create({relicObj = tbl.relicObj, rewards = tbl.rewards})
    PopupViewController:addPopupView(view)
end

function RelicLuckyView:onEnter()
    -- body
    gNotifierCenter:listen(Events.RelicOnGetLuckInfo, self.onGetLuckInfo, self)
    gNotifierCenter:listen(Events.RelicOnLuckDaw, self.onLuckDraw, self)
    gNotifierCenter:listen(Events.RelicOnLocking, self.onLocking, self)
    gNotifierCenter:listen(Events.RelicOnExchangeRelic, self.onExchangeRelic, self)
    registerScriptObserver(self,self.refreshItem, MSG_TOOL_CHANGE)
end

function RelicLuckyView:onExit()
    -- body
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    gNotifierCenter:ignoreScope(self)
    self:stopCutDown()
end

--------------RelicLuckyCell-------------
-- 转动cell
function RelicLuckyCell:create(idx)
    local cell = RelicLuckyCell.new()
    CCBLoadFile('RelicLuckyCell', cell)
    cell:initCell(idx)
    return cell
end

function RelicLuckyCell:initCell(idx)
    registerNodeEventHandler(self)
    self.control = RelicController:getInstance()
    self.relicModel = self.control:getRelicModel()
    self.configModel = self.control:getConfigModel()
    self.m_idx = idx
    self.m_sprs = {} --spr列表
    self.m_totalSpr = 3 --循环的spr个数
    self.m_sprWidth = 624 --spr宽度
    self.m_fontIdx = 1 --最前边的spr
    for i = 1, self.m_totalSpr do
        local root = RelicLuckyRollCell:create(self.m_idx)

        self.m_nodeRoll:addChild(root)
        root:setPositionX(self.m_sprWidth*(i-1))
        table.insert(self.m_sprs, root)
    end
end

function RelicLuckyCell:resetPlay()
    -- 重置
    self:stopAllActions()
    self.m_nodeRoll:setPositionX(0)
    self.m_fontIdx = 1
    local relicId = self.m_info.relicId
    for i,v in ipairs(self.m_sprs) do
        local _id = nil
        if i == 1 then
            _id = relicId
        end
        self:setIcon(v, _id)
        v:setPositionX(self.m_sprWidth*(i-1))
    end
end

function RelicLuckyCell:startPlay(i, info, callback)
    -- 转动
    self.m_info = info
    self.m_callback = callback
    local relicId = self.m_info.relicId
    if info.lock == '1' then
        if callback then
            callback()
        end
        return
    end
    local totalNum = 10
    local nowNum = 0
    local delay = cc.DelayTime:create(0.1*(i-1))
    local actFloat = cc.ActionFloat:create(2, 0, self.m_sprWidth*totalNum, function (value)
        local x = -value
        local spr = self.m_sprs[self.m_fontIdx]
        local sprX = spr:getPositionX()
        local parentX = sprX+x
        if parentX<-self.m_sprWidth then
            -- change
            spr:setPositionX(sprX+self.m_sprWidth*self.m_totalSpr)
            self.m_fontIdx = self.m_fontIdx%self.m_totalSpr+1
            nowNum = nowNum+1
            if nowNum == totalNum-2 then
                -- result
                Dprint('----RelicLucky', self.m_idx, relicId)
                self:setIcon(spr, relicId)
            else
                -- other
                self:setIcon(spr)
            end
        end
        self.m_nodeRoll:setPositionX(-value)
    end)
    actFloat = tolua.cast(cc.EaseOut:create(actFloat, 2), "cc.ActionEase")
    local sequence = cc.Sequence:create(delay, actFloat, cc.DelayTime:create(0.1), cc.CallFunc:create(function ()
        self:playEnd()
    end))
    self:runAction(sequence)
end

function RelicLuckyCell:playEnd()
    -- 转动结束
    self:resetPlay()
    if self.m_callback then
        self.m_callback()
    end
end

function RelicLuckyCell:setIcon(spr, relicId)
    -- 设置图片
    if string.isNilOrEmpty(relicId) then
        -- random
        local idx = math.random(#self.m_relicIds)
        relicId = self.m_relicIds[idx]
    end
    spr:refreshCell(relicId)
end

function RelicLuckyCell:refreshCell(info, idx, relicIds)
    -- body
    self.m_info = info
    self.m_relicIds = relicIds
    self.m_idx = idx
    self:resetPlay()
    local lock = info.lock
    local lockPath = 'relic_icon_03.png'
    if lock == '1' then
        --lock
        lockPath = 'relic_icon_02.png'
    end
    self.m_sprLock:setSpriteFrame(CCLoadSprite:loadResource(lockPath))
    self:playSpine(lock == '1')
end

function RelicLuckyCell:playSpine(state)
    -- 播放锁定协议
    if state then
        if not self.m_spine then
            self.m_spine = Utils.createSpine('relicLucky_face', 'XHhuang', 'sk_relicLucky_face')
            if self.m_spine then
                self.m_effectNode:addChild(self.m_spine)
                self.m_spine:setPositionY(-2) --动画调整
                self.m_spine:setScaleX(1.02)
            end
        end
        if self.m_spine then
            self.m_spine:setVisible(true)
        end
    elseif self.m_spine then
        self.m_spine:setVisible(false)
    end
end

function RelicLuckyCell:onClickLock()
    if not self:checkLock() then
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local cmdManager = self.control:getCmdManager()
    cmdManager:reqLocking(self.m_info.index)
end

function RelicLuckyCell:checkLock()
    -- 是否可以点击锁定
    -- 52376516=无法锁定！最多可以锁定4条。
    if self.m_info.lock == '1' then
        return true
    end
    local lucyInfo = self.relicModel:getRelicLuckInfo()
    local relicDraws = lucyInfo.relicDraws or {}
    local num_lock = 0
    local lastRelicId = nil
    for i,v in ipairs(relicDraws) do
        if self.m_info.index ~= v.index and v.lock == '1' then
            num_lock = num_lock +1
        end
        if v.lock == '1' then
            lastRelicId = v.relicId
        end
    end
    if num_lock == #relicDraws-1 then
        LuaController:flyHint("", "",  getLang('52376516'))
        return false
    end
    -- 只能锁定通relicId的
    --52045617=无法锁定不同珍宝
    if not string.isNilOrEmpty(lastRelicId) and lastRelicId ~= self.m_info.relicId then
        LuaController:flyHint("", "",  getLang('52045617'))
        return false
    end
    return true
end

function RelicLuckyCell:onEnter()
    -- body
    -- gNotifierCenter:listen(Events.RelicOnLocking, self.onLocking, self)
end
function RelicLuckyCell:onExit()
    -- body
    -- gNotifierCenter:ignoreScope(self)
end


-----------------RelicLuckyRollCell--------------------

function RelicLuckyRollCell:create(idx)
    local cell = RelicLuckyRollCell.new()
    CCBLoadFile('RelicLuckyRollCell', cell)
    cell:initCell(idx)
    return cell
end

function RelicLuckyRollCell:initCell(idx)
    self.control = RelicController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.m_picY = {-66*4, -66*3, -66*2, -66*1, 0}
    self.m_icon:setPositionY(self.m_picY[idx])
end

function RelicLuckyRollCell:refreshCell(relicId)
    local relicCfg = self.configModel:getRelicById(relicId)
    local bgs = {
        ['0'] = "relic_bg_bai.png",
        ['1'] = "relic_bg_lv.png",
        ['2'] = "relic_bg_lan.png",
        ['3'] = "relic_bg_zi.png",
        ['4'] = "relic_bg_cheng.png",
        ['5'] = "relic_bg_jin.png",
    }
    local bg = self.m_bg
    local icon = self.m_icon
    local name = self.m_name
    bg:setSpriteFrame(CCLoadSprite:loadResource(bgs[relicCfg.color]))
    RelicBase:setRelicBigIcon(icon, relicCfg.icon)
    name:setString(getLang(relicCfg.name))
    RelicBase:setNameColor(name, relicCfg.color)
end

--------------RelicLuckyRwdCell-------------
-- 奖励cell
function RelicLuckyRwdCell:create()
    local cell = RelicLuckyRwdCell.new()
    CCBLoadFile('RelicLuckyRwdCell', cell)
    cell:initCell()
    return cell
end

function RelicLuckyRwdCell:initCell()
    self.control = RelicController:getInstance()
    self.configModel = self.control:getConfigModel()
    self.ccbNode:setPosition(cc.p(40, 40))
    self.m_btnRelic:setSwallowsTouches(false)
end

function RelicLuckyRwdCell:refreshCell(info, idx)
    -- body
    self.m_info = info
    local baseConfig = self.configModel:getRelicById(info)
    RelicBase:setRelicBaseUI({
        color = self.m_sprColor,
        icon = self.m_sprIcon
    }, baseConfig)
end

function RelicLuckyRwdCell:onClickRelic()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.relic.view.RelicDetailView'):create(self.m_info, false)
    PopupViewController:addPopupView(view)
    view:updateBottom({state = 'upStar'})
end

return RelicLuckyView