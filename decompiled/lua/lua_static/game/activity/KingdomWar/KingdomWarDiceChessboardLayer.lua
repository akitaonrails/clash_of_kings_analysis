local KingdomWarDiceChessboardLayer =
    class(
    "KingdomWarDiceChessboardLayer",
    function()
        return cc.Layer:create()
    end
)

function KingdomWarDiceChessboardLayer:create(actId)
    local view = KingdomWarDiceChessboardLayer.new()
    Drequire("game.activity.KingdomWar.KingdomWarDiceChessboardLayer_ui"):create(view, 0)
    if view:initView(actId) then
        return view
    end
end

function KingdomWarDiceChessboardLayer:initView(actId)
    self.actId = actId
    self.diceCtl = require("game.FestivalActivities.FestivalActivitiesDiceController").getInstance()
    local data = self.diceCtl:getData(self.actId)

    local posX = -228
    local posY = -90
    local xmlData = CCCommonUtilsForLua:getGroupByKey("lets_dice_reward_list")
    local chessboard = {}
    for k,v in pairs(xmlData) do
        table.insert(chessboard, v)
    end
    table.sort(chessboard, function (a, b)
        return tonumber(a["local"]) < tonumber(b["local"])
    end)
    self.boardSize = #chessboard
    if self.boardSize == 0 then return true end
    -- 计算layer高度
    local rows = 0
    if self.boardSize < 6 then
        rows = 1
    elseif self.boardSize % 6 == 0 then
        rows = math.floor(self.boardSize / 6) * 2
    elseif self.boardSize % 6 >= 1 then
        rows = math.floor(self.boardSize / 6) * 2 + 1
    end
    self:setContentSize(self:getContentSize().width, rows * 117 + 150)
    self.ui.m_mainNode:setPositionY(rows * 117 + 150)
    -- 绘制棋盘
    for i = 1, self.boardSize do
        -- 计算位置
        if i == 1 then
        elseif i % 6 == 0 or i % 6 == 1 then
            posY = posY - 117
        else
            if math.floor(i / 6) % 2 == 0 then
                posX = posX + 114
            else
                posX = posX - 114
            end
        end
        --bg
        local bgPic = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel",  self.actId, "bgPic"),"|")
        local node = cc.Node:create()
         local bgPath = ""
        if #bgPic > 2 then
            bgPath = bgPic[1]
            if i == 1 then
               bgPath = bgPic[2]
            elseif i == self.boardSize then
               bgPath = bgPic[3]
            end
        end     
       
        local spr = CCLoadSprite:createSprite(bgPath)
        node:addChild(spr)
        -- 终点添加旗帜
        if i == self.boardSize then
            local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
            local json = rootPath .. "chess.json"
            local atlas = rootPath .. "sk_kingdomWar_chess.atlas"
            if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
                local animationObj = IFSkeletonAnimation:call("create", json, atlas)
                if animationObj then
                    animationObj:setTag(1)
                    animationObj:setToSetupPose()
                    animationObj:setAnimation(0, "piaoqi", true)
                    node:addChild(animationObj)
                    animationObj:setPositionY(-20)
                end
            end
        end
        -- 非起点终点添加item
        if i ~= 1 and i ~= self.boardSize then
            --icon
            local itemNode = cc.Node:create()
            node:addChild(itemNode)
            local itemNumBg = CCLoadSprite:call("createSprite", "BG_yingxiongdengji.png")
            node:addChild(itemNumBg)
            itemNumBg:setScaleX(-0.7)
            itemNumBg:setScaleY(0.7)
            itemNumBg:setAnchorPoint(0, 0.5)
            itemNumBg:setPosition(cc.p(48,-25))
            local itemNum = cc.Label:create()
            node:addChild(itemNum)
            itemNum:setAnchorPoint(1, 0.5)
            itemNum:setPosition(cc.p(46,-25))
            local tbl = {itemId = chessboard[i].item_id, type = 0, num = chessboard[i].number}
            LibaoCommonFunc.createItemInfoShow(tbl, itemNode, 78, nil, itemNum, nil, true)
            local frame = CCLoadSprite:call("getSF", self:getChessBg(chessboard[i].item_id))
            if frame then
                itemNode:getChildByTag(GOODS_BG_TAG):setSpriteFrame(frame)
                itemNode:getChildByTag(GOODS_BG_TAG):setScale(1.2)
            end
            --label
            local numLabel = cc.Label:create()
            numLabel:setString(i-1)
            numLabel:setSystemFontSize(18)
            node:addChild(numLabel)
            numLabel:setPositionY(-44)
            --tick
            local tick = CCLoadSprite:call("createSprite", "green_yes.png")
            node:addChild(tick)
            tick:setScale(0.7)
            tick:setPositionY(-50)
            tick:setTag(666)
            tick:setVisible(false)
        end

        self.ui.m_mainNode:addChild(node)
        node:setPosition(cc.p(posX, posY))
        node:setTag(i)
    end
    -- 添加棋子
    self.chessPos = 1 + atoi(data.curBox)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "chess.json"
    local atlas = rootPath .. "sk_kingdomWar_chess.atlas"
    if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then
            animationObj:setToSetupPose()
            animationObj:setAnimation(0, "dj", true)
            self.ui.m_mainNode:addChild(animationObj)
            animationObj:setPosition(cc.p(self.ui.m_mainNode:getChildByTag(self.chessPos):getPositionX(),self.ui.m_mainNode:getChildByTag(self.chessPos):getPositionY()-20))
            self.m_chessObj = animationObj
        end
    end
    self:updateUI()
    return true
end

function KingdomWarDiceChessboardLayer:updateUI()
    local data = self.diceCtl:getData(self.actId)
    local tickList = data.tickArray
    if tickList then
        for i=1, self.boardSize do
            local node = self.ui.m_mainNode:getChildByTag(i)
            if node then
                local tick = node:getChildByTag(666)
                if tick then
                    if tickList[i-1] == "tick" then
                        tick:setVisible(true)
                    else
                        tick:setVisible(false)
                    end
                end
            end
        end
    end
end

function KingdomWarDiceChessboardLayer:jumpAni(jumpNum)
    if self.m_chessObj then
        self.aimChessPos = self.chessPos + jumpNum
        if self.aimChessPos > self.boardSize-1 then
            self.aimChessPos = self.boardSize
        end
        self.m_chessObj:setAnimation(0, "tiao", true)
        local move = cc.MoveTo:create(0.35, cc.p(self.ui.m_mainNode:getChildByTag(self.chessPos+1):getPositionX(),self.ui.m_mainNode:getChildByTag(self.chessPos+1):getPositionY()-20))
        local function callback()
            self.chessPos = self.chessPos + 1
            if self.aimChessPos > self.chessPos then
                local move = cc.MoveTo:create(0.35, cc.p(self.ui.m_mainNode:getChildByTag(self.chessPos+1):getPositionX(),self.ui.m_mainNode:getChildByTag(self.chessPos+1):getPositionY()-20))
                self.m_chessObj:runAction(cc.Sequence:create(move, cc.DelayTime:create(0.45),self.m_callFunc))
                self.ui.m_mainNode:getChildByTag(self.chessPos+1):runAction(cc.Sequence:create(cc.DelayTime:create(0.4),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10))))
            else
                self.m_chessObj:setAnimation(0, "dj", true)
                if self.chessPos == self.boardSize then
                    self.chessPos = 1
                    self.m_chessObj:setPosition(cc.p(self.ui.m_mainNode:getChildByTag(1):getPositionX(),self.ui.m_mainNode:getChildByTag(1):getPositionY()-20))
                    CCSafeNotificationCenter:postNotification("MSG_DICE_BACK_TO_START")
                end
                self:updateUI()
            end
        end
        self.m_callFunc = cc.CallFunc:create(callback)
        self.m_chessObj:runAction(cc.Sequence:create(move,cc.DelayTime:create(0.45), self.m_callFunc))
        self.ui.m_mainNode:getChildByTag(self.chessPos+1):runAction(cc.Sequence:create(cc.DelayTime:create(0.4),cc.MoveBy:create(0.1,cc.p(0,-10)),cc.MoveBy:create(0.1,cc.p(0,10))))
        
    end
end

function KingdomWarDiceChessboardLayer:onEnter()
    local function callback(ref)
        local tbl = dictToLuaTable(ref)
        if tbl.jumpNum and tonumber(tbl.jumpNum) > 0 then
            self:jumpAni(tonumber(tbl.jumpNum))
        end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_CHESS_JUMP")
    
end

function KingdomWarDiceChessboardLayer:onExit()
    unregisterScriptObserver(self, "MSG_CHESS_JUMP")
end

function KingdomWarDiceChessboardLayer:getChessBg(itemId)
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
    if tinfo == nil then return end
    local color = atoi(tinfo:getProperty("color"))
    if color == nil then return end
    color = color + 1
    if color == 1 then
        return "BG_Guozhan_item_1.png"
    elseif color == 2 then
        return "BG_Guozhan_item_2.png"
    elseif color == 3 then
        return "BG_Guozhan_item_3.png"
    elseif color == 4 then
        return "BG_Guozhan_item_4.png"
    elseif color == 5 then
        return "BG_Guozhan_item_5.png"
    elseif color == 6 then
        return "BG_Guozhan_item_6.png"
    else
        return "BG_Guozhan_item_1.png"
    end
end

return KingdomWarDiceChessboardLayer
