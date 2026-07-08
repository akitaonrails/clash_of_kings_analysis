-- @Author:fenghaibin 
-- @Date: 2022-08-09
-- @Description: 战斗展示优化 弹出节点
local BattleDeathNode = class("BattleDeathNode", cc.Node)

function BattleDeathNode:ctor(param)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleDeath_face")
    self:initSelf(param)
end

function BattleDeathNode:initSelf(param)
    self.m_data = param
    local iconType = param.iconName
    local comPic = 'BattleDeath_'
    local totalNum = param.deathNum + param.hurtNum + param.liveNum
    local perCnt = param.deathNum / totalNum
    local showBoomPer = atoi(luaXmlController:getPropByIdGroup("data_config", "boomkill", "k7"))
    if param.deathNum > 0 and totalNum > 0 and perCnt > showBoomPer then
        comPic = 'BattleDeath_boom_'
    end

    local iconTypeName = comPic .. 'type' .. iconType
    local iconTypeSpr = utils.getSafeSprite(iconTypeName, 'BattleDeath_type1.png')
    if iconTypeSpr then
        iconTypeSpr:setScale(0.8)
        self:addChild(iconTypeSpr)
    end

    local nums = {}
    local num = param.deathNum
    while num>0 do
        table.insert(nums, 1, num%10)
        num = math.floor(num/10)
    end
    if table.isNilOrEmpty(nums) then
        nums = {0}
    end
    for k,v in ipairs(nums) do
        local spriteFrameName = table.concat({comPic, 'num', v, ".png"})
        local picFrame = utils.getSafeSprite(spriteFrameName, 'BattleDeath_num0.png')
        if picFrame then
            picFrame:setPositionX(15 + 35 * k)
            self:addChild(picFrame)
        end
    end

    local killTxtPic
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        killTxtPic = comPic .. 'kill1.png'
    else
        killTxtPic = comPic .. 'kill2.png'
    end

    local killTxtSpr = utils.getSafeSprite(killTxtPic, 'BattleDeath_kill2.png')
    if killTxtSpr then
        killTxtSpr:setPositionX(20-(iconTypeSpr:getContentSize().width*0.8/2))
        killTxtSpr:setScale(1.3)
        killTxtSpr:setAnchorPoint(ccp(1, 0.5))
        self:addChild(killTxtSpr)
    end
end

return BattleDeathNode