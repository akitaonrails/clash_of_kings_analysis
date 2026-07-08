-- @Author: yanwei
-- @Date: 2021-11-18 14:31:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-18 14:31:09
-- 信物重塑
local HeroBadgeReforge = class('HeroBadgeReforge', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local ItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')

function HeroBadgeReforge:create(attInfo)
    local view = HeroBadgeReforge.new()
    Drequire("game.hero.badge.HeroBadgeReforge_ui"):create(view, 5)
    if view:initView(attInfo) then
        return view
    end
end

function HeroBadgeReforge:initView(attInfo)
    self.m_attInfo = attInfo
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self.configModel = self.control:getConfigModel()
    local effectConfig = attInfo.config
    self.m_attrStar = tonumber(effectConfig.star) --属性的星级
    self.m_heroBadge = self.badgeModel:getHeroBadgeByUuid(attInfo.badgeUuid)
    -- 塑造配置
    self.reforgeConfig = self.configModel:getHeroBadgeReforgeByColorStar(effectConfig.color, effectConfig.star)
    self.m_needNum = tonumber(self.reforgeConfig.costBadgeNum)
    self.m_selectNum = 0
    
    self.m_badgeData = {}
    self.m_selects = {}
    self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})

    local costItemId = self.reforgeConfig.costItemId
    self.m_itemId = costItemId
    if not string.isNilOrEmpty(costItemId) then
        CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.ui.m_nodeIcon, cc.size(50, 50))
        self.ui.m_nodeIcon:removeChildByTag(GOODS_BG_TAG)
    end
    return true
end

function HeroBadgeReforge:updateView()
    self.m_reforgeInfo = self.badgeModel:getReforgeInfo(self.m_heroBadge.uuid, self.m_attrStar)
    local effect = self.m_reforgeInfo.effect
    local reforge = self.m_reforgeInfo.reforge
    local randomConfig = self.configModel:getRandomById(effect.effect)
    local content = getLang(randomConfig.effect_name)..self.control:getEffectStr(randomConfig.effect, effect.value)
    self.ui.m_labelCurEffect:setString(content)
    if reforge then
        randomConfig = self.configModel:getRandomById(reforge.reforge)
        content = getLang(randomConfig.effect_name)..self.control:getEffectStr(randomConfig.effect, reforge.value)
        self.ui.m_labelNextEffect:setString(content)
    else
        self.ui.m_labelNextEffect:setString('???')
    end

    self.m_badgeData = self.badgeModel:getReforgeList(self.reforgeConfig.costBadgeColor, self.m_heroBadge.uuid)
    Utils.reloadData(self.m_tableView.m_tableView)

    self.m_itemEnough = true
    self.ui.m_itemNode:setVisible(false)
    if not string.isNilOrEmpty(self.m_itemId) then
        self.ui.m_itemNode:setVisible(true)
        local userCount = Utils.getItemNum(self.m_itemId)
        local count = tonumber(self.reforgeConfig.costItemNum)
        self.ui.m_itemSum:setString(CC_ITOA_2K(userCount)..'/')
        self.ui.m_itemNum:setString(CC_CMDITOA(count))
        local color = cc.c3b(255,255,255)
        if count>userCount then
            color = cc.c3b(255,0,0)
            self.m_itemEnough = false
        end
        self.ui.m_itemNum:setColor(color)
    end
    self.ui.m_btnSave:setEnabled(not not reforge)

    self:refreshSelState()
end

function HeroBadgeReforge:refreshSelState()
    -- 选中后的刷新
    local colorDialog = ItemBase:getColorDialog(self.reforgeConfig.costBadgeColor)
    local content = {getLang(colorDialog), getLang('671746')}-- 671746=护身符
    self.ui.m_labelName:setString(table.concat(content))
    self.ui.m_lblNum:setString(self.m_selectNum..'/'..self.m_needNum)
end

function HeroBadgeReforge:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_badgeData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.hero.badge.HeroBadgeReforgeCell'):create()
	end
	cell:refreshCell(self.m_badgeData[dataIdx], idx, self.m_selects);
	return cell
end

function HeroBadgeReforge:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_badgeData/3)
end

function HeroBadgeReforge:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 3
end

function HeroBadgeReforge:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return 200, 190
end

function HeroBadgeReforge:onClickGet()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function HeroBadgeReforge:onClickBack()
    PopupViewController:call("goBackPopupView")
end

function HeroBadgeReforge:onClickInfo()
    local view = Drequire('game.hero.badge.HeroBadgeProsInfo'):create(self.m_attInfo)
    PopupViewController:addPopupView(view)
end

function HeroBadgeReforge:onClickSave()
    -- 保存
    local reforge = self.m_reforgeInfo.reforge
    if not reforge then
        -- 未重塑
        return
    end
    local function done()
        local cmdManager = self.control:getCmdManager()
        local costBadge = {}
        for k,v in pairs(self.m_selects) do
            table.insert(costBadge, k)
        end
        costBadge = table.concat(costBadge, ';')
        cmdManager:reqReforgeSave(self.m_heroBadge.uuid, reforge.effect)
    end
    -- 52246690=是否替换护身符属性？
    YesNoDialog:call("show", getLang("52246690"), cc.CallFunc:create(done))
end

function HeroBadgeReforge:onClickReforge()
    -- 洗练
    if self.m_selectNum<self.m_needNum then
        -- 数量
        LuaController:flyHint("", "", getLang("E100171"))--E100171=不满足条件
        return
    end
    local costItemId = self.reforgeConfig.costItemId
    if not string.isNilOrEmpty(costItemId) then
        local userCount = Utils.getItemNum(costItemId)
        local count = tonumber(self.reforgeConfig.costItemNum)
        if count>userCount then
            -- 道具
            LuaController:flyHint("", "", getLang("E100171"))--E100171=不满足条件
            return
        end
    end
    local function done()
        local cmdManager = self.control:getCmdManager()
        local costBadge = {}
        for k,v in pairs(self.m_selects) do
            table.insert(costBadge, k)
        end
        costBadge = table.concat(costBadge, ';')
        local effect = self.m_reforgeInfo.effect
        cmdManager:reqReforge(self.m_heroBadge.uuid, effect.effect, costBadge)
    end
    --52246691=是否消耗护身符进行重塑？
    YesNoDialog:call("show", getLang("52246691"), cc.CallFunc:create(done))
end

function HeroBadgeReforge:onSelectItem(idx)
    -- 选中
    local heroBadge = self.m_badgeData[idx]
    local uuid = heroBadge.uuid
    if self.m_selects[uuid] then
        self.m_selects[uuid] = nil
        self.m_selectNum = self.m_selectNum-1
    else
        if self.m_selectNum>=self.m_needNum then
            -- 已满
            return
        end
        if heroBadge.lock == '1' then
            LuaController:flyHint("", "", getLang("52246689")) --52246689=护身符已被锁定
            return
        end
        self.m_selects[uuid] = heroBadge
        self.m_selectNum = self.m_selectNum+1
    end
    self:refreshSelState()
end

function HeroBadgeReforge:onReforge()
    -- 重塑
    self.m_selects = {}
    self.m_selectNum = 0
    self:updateView()
end

function HeroBadgeReforge:onReforgeSave()
    -- 保存重塑
    self:updateView()
end

function HeroBadgeReforge:onEnter()
    gNotifierCenter:listen(Events.HeroBadgeOnReforge, self.onReforge, self)
    gNotifierCenter:listen(Events.HeroBadgeOnReforgeSave, self.onReforgeSave, self)
    gNotifierCenter:listen(Events.HeroBadgeSelectReforgeItem, self.onSelectItem, self)

    self:updateView()
end

function HeroBadgeReforge:onExit()
    gNotifierCenter:ignoreScope(self)
end

return HeroBadgeReforge