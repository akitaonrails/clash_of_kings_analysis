-- @Author: yanwei
-- @Date: 2022-03-21 15:02:46
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-03-21 15:02:46
-- 圣器获得
local RelicReward = class('RelicReward', PopupBaseView)
local RelicBase = Drequire('game.NightCity.relic.RelicBase')

function RelicReward:create(params)
    local view = RelicReward.new()
    CCBLoadFile('RelicReward', view)
    if view:initView(params) then
        return view
    end
end

function RelicReward:initView(params)
    if not self:init(true, 1) then
        return false
    end
    registerTouchHandler(self)
    self.m_params = params
    local relicList = params.relicList
    local relicObj = params.relicObj
    local rewards = params.rewards
    -- check relicList relicObj rewards
    if table.isNilOrEmpty(relicList) and table.isNilOrEmpty(rewards) and table.isNilOrEmpty(relicObj) then
        return false
    end
    local relicId = nil
    if not table.isNilOrEmpty(relicList) then
        relicId = relicList[1].relicId
    end
    if not table.isNilOrEmpty(relicObj) then
        relicId = relicObj.relicId
    end
    self.m_nodeRelic:setVisible(not not relicId)
    if relicId then
        -- 圣器
        local control = RelicController:getInstance()
        local relicModel = control:getRelicModel()
        local _relicObj = relicModel:getRelicById(relicId)
        RelicBase:setRelicUI({
            color = self.m_sprColor,
            icon = self.m_sprIcon,
            star = {node=self.m_nodeStar}
        }, _relicObj)
        self.m_labelTitle:setString(getLang('52376403'))--52376403=恭喜你获得珍宝
    elseif rewards then
        -- 道具
        local goodsId = rewards[1].itemId
        local num = rewards[1].itemCount
        local goods_type = RewardTypeConfig.R_GOODS
        local rwdNode = utils.makeGoodsIcon(goodsId, num, goods_type)
        self.m_nodeRwd:addChild(rwdNode)
        self.m_labelTitle:setString(getLang('52045564'))--52045564=已将你重复获得的圣器转化为升星碎片
    end

    CCCommonUtilsForLua:setButtonTitle(self.m_btn, getLang('101274'))--101274=确定
    return true
end

function RelicReward:onTouchBegan(x, y)
    if isTouchInsideVis(self.m_touchNode, x, y) then
        return false
    end
    return true
end

function RelicReward:onTouchMoved(x, y)
end

function RelicReward:onTouchEnded(x, y)
    if not isTouchInsideVis(self.m_touchNode, x, y) then
        self:onClickClose()
    end
end

function RelicReward:onClickClose()
    self:call('closeSelf')
end

return RelicReward