local PaoKuMainLevelNodeCell = class("PaoKuMainLevelNodeCell", function() return cc.Node:create() end)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()

local State = {
    Complete = 0, -- 已完成
    Current = 1, -- 当前
    Lock = 2, -- 未解锁
}

function PaoKuMainLevelNodeCell:create()
    local cell = PaoKuMainLevelNodeCell.new()
    Drequire("game.paoku.mainLevel.PaoKuMainLevelNodeCell_ui"):create(cell)

    return cell	
end

function PaoKuMainLevelNodeCell:refreshData(data)
    if data then
        self.m_data = data
    end

    local mainData = PaoKuController:getMainData()
    local curLevel = mainData.curLevel
    local myLevel = tonumber(self.m_data.level)
    self.m_state = State.Complete
    local flagName = "paoku_icon_qi_tongguo.png"
    if curLevel == myLevel and not mainData.bReward then
        self.m_state = State.Current
        flagName = "paoku_icon_qi_dangqian.png"
    elseif curLevel < myLevel then
        self.m_state = State.Lock
        flagName = "paoku_icon_qi_zhengchang.png"
    end 

    self.ui.m_conditionNode:setVisible(false)
    self.ui.m_showLevelNode:setVisible(true)
    self.ui.m_levelNum:setString(getLang("52802694", self.m_data.level))

    if self.m_data.condition then
        local vec = string.split(self.m_data.condition, ";")
        if #vec == 2 then
            local buildId = vec[1]
            local buildType = tonumber(vec[1])
            local needLevel = tonumber(vec[2])
            local buildId = FunBuildController:call("getMaxLvBuildByType", buildType)
            local info = FunBuildController:call("getFunbuildForLua", tonumber(buildId))
            local buildLevel = info:getProperty("level")
            if buildLevel == 30 then
                buildLevel = buildLevel + info:getProperty("starNum")
            end

            if needLevel > buildLevel then
                self.m_state = State.Lock
                --flagName = "paoku_icon_qi_zhengchang.png"
                self.ui.m_conditionNode:setVisible(true)
                self.ui.m_showLevelNode:setVisible(false)

                local name = CCCommonUtilsForLua:getPropById(tostring(buildType), "name")
                local buildName = getLang(name)
                local des = getLang("52803095", buildName, tostring(needLevel))
                self.ui.m_des:setString(des)
            end
        end
    end

    local spFlag = CCLoadSprite:call("getSF", flagName)
    if spFlag then
        self.ui.m_flag:setSpriteFrame(spFlag)
    end

    local goods = self.m_data.s_goods
    if mainData.serverReward == 0 then
        goods = self.m_data.s_goods_1
    end

    local ColorsBG = {
        [0] = "paoku_daojudi_hong.png",
        [1] = "paoku_daojudi_lv.png",
        [2] = "paoku_daojudi_lan.png",
        [3] = "paoku_daojudi_zi.png",
        [4] = "paoku_daojudi_cheng.png",
        [5] = "paoku_daojudi_jin.png"
    }

    self.ui.m_iconNode:removeAllChildren()
    if goods and self.m_state ~= State.Complete then
        self.ui.m_iconBg:setVisible(true)
        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goods, "icon")
        local color = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goods, "color")
        local colorBgName = ColorsBG[tonumber(color)]
        local spColor = CCLoadSprite:call("getSF", colorBgName)
        if spColor then
            self.ui.m_iconBg:setSpriteFrame(spColor)
            self.ui.m_iconBg:setScale(1.3)
        end

        local icon = CCLoadSprite:createSprite(iconName..".png")
        self.ui.m_iconNode:addChild(icon)
	    CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 60, true)
    else
        self.ui.m_iconBg:setVisible(false)
    end

    return true
end

function PaoKuMainLevelNodeCell:onClickBtn1()
    if self.m_state ~= State.Complete then
        local bAttack = self.m_state ~= State.Lock 
        local view = Drequire('game.paoku.mainLevel.PaoKuMainLevelPopView'):create(self.m_data, bAttack)
        PopupViewController:addPopupView(view)
    end
end


return PaoKuMainLevelNodeCell