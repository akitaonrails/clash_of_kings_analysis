local FestivalActivitiesDiceCell =
    class(
    "FestivalActivitiesDiceCell",
    function()
        return cc.Layer:create()
    end
)

function FestivalActivitiesDiceCell:create(curRound)
    local view = FestivalActivitiesDiceCell.new()
    Drequire("game.FestivalActivities.FestivalActivitiesDiceCell_ui"):create(view, 0)
    if view:initView(curRound) then
        return view
    end
end

function FestivalActivitiesDiceCell:initView(curRound)
    self.ui.m_mainNode:removeAllChildren()
    local posX = 0
    local posY = -70
    local xmlData = CCCommonUtilsForLua:getGroupByKey("lets_dice_round_reward")
    local dataList = {}
    for k, v in pairs(xmlData) do
        table.insert(dataList, v)
    end
    table.sort(
        dataList,
        function(a, b)
            return tonumber(a.round) < tonumber(b.round)
        end
    )
    local size = #dataList
    if curRound > size then
        curRound = size
    end
    if size == 0 then
        return true
    end
    -- 计算layer高度
    local rows = math.ceil(size / 5)
    self:setContentSize(self:getContentSize().width, rows * 91.6 + 50)
    self.ui.m_mainNode:setPositionY(rows * 91.6 + 50)
    -- 绘制
    for i = 1, size do
        -- 计算位置
        local x = posX
        if i % 5 == 0 then
            x = x + 91.6 * 5
        else
            x = x + 91.6 * (i % 5)
        end
        local y = posY - 120 * math.ceil(i / 5 - 1)

        local node = cc.Node:create()
        local itemNode = cc.Node:create()
        node:addChild(itemNode)
        local itemNumBg = CCLoadSprite:call("createSprite", "BG_yingxiongdengji.png")
        node:addChild(itemNumBg)
        itemNumBg:setScaleX(-0.7)
        itemNumBg:setScaleY(0.7)
        itemNumBg:setAnchorPoint(0, 0.5)
        itemNumBg:setPosition(cc.p(35, -26))
        local itemNum = cc.Label:create()
        node:addChild(itemNum)
        itemNum:setAnchorPoint(1, 0.5)
        itemNum:setPosition(cc.p(33, -26))
        local tbl = {itemId = dataList[i].item_id, type = 0, num = dataList[i].number}
        LibaoCommonFunc.createItemInfoShow(tbl, itemNode, 74, nil, itemNum, nil, true)
        local itemKuang = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
        node:addChild(itemKuang)
        itemKuang:setScale(0.75)
        local roundBg = CCLoadSprite:call("createSprite", "BG_jinengmingcheng.png")
        node:addChild(roundBg)
        roundBg:setPositionY(52)
        -- local roundNum = cc.Label:create()
        local roundNum = cc.Marquee:createEasy(getLang("550080", i), {x=0, y=0, width=80, height=25}, 18, 8)
        roundNum:setAnchorPoint(cc.p(0.5, 0.5))
        node:addChild(roundNum)
        roundNum:setPositionY(52)
        -- roundNum:setSystemFontSize(18)
        -- roundNum:setString(getLang("550080", i))
        --当前轮添加特效
        if i == atoi(curRound) then
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
            local plistPath = rootPath.."skinparticle/"
            local tblParticle = {
                {"shaizikuang_1.plist"}
            }
            for _,parInfo in pairs(tblParticle) do
                local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[1])
                if particle then
                    node:addChild(particle)
                    particle:setContentSize(99999,99999)
                end
            end
        end
        --之前轮添加领取对勾
        if i < atoi(curRound) then
            local tick = CCLoadSprite:call("createSprite", "green_yes.png")
            node:addChild(tick)
            tick:setScale(1.1)
        end

        self.ui.m_mainNode:addChild(node)
        node:setPosition(cc.p(x, y))
        node:setTag(i)
    end

    return true
end

function FestivalActivitiesDiceCell:updateUI()
end

function FestivalActivitiesDiceCell:onEnter()
end

function FestivalActivitiesDiceCell:onExit()
end

return FestivalActivitiesDiceCell
