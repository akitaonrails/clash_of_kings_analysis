local QuizBetController = class("QuizBetController")

local GameType = {
    Dragon = 0,
    WorldCup = 1, 
    QatarWorldCup = 2
}

local _QuizBetInstance = nil

function QuizBetController.getInstance()
    if not _QuizBetInstance then
        _QuizBetInstance = QuizBetController.new()
    end

    return _QuizBetInstance
end

function QuizBetController:ctor()
    self:getGameGambleConfig()
end

function QuizBetController:purge()
    self:tryDestroyIcon()
    _QuizBetInstance = nil
end

function QuizBetController:getGameGambleConfig()
    self.betType = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k1"))
    self.betFunKey = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k2")
    local tmpDate = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k3")
    self.betDateTbl = string.split(tmpDate, ";")
    self.betItemId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k4")
    local tmpBenefit = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k5")
    self.betBenefitTbl = string.split(tmpBenefit, ";")
    local tmpDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k6")
    self.betDialogTbl = string.splitNSep(tmpDialog, "|;")
    self.betFaqId = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "quiz_bet", "k7")
end

function QuizBetController:createUIIcon() 
    if not string.isNilOrEmpty(self.betFunKey) 
    and CCCommonUtilsForLua:isFunOpenByKey(self.betFunKey) 
    and self.betType == GameType.QatarWorldCup then
        self:tryCreateIcon()
    end
end

function QuizBetController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function QuizBetController:getIconConfig()
	return {iconName = "game.CommonPopup.QuizBet.QuizBetEnterIcon", iconType = 1, order = 1.60}
end

function QuizBetController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

-- 获取竞猜信息
function QuizBetController:reqGameGambleData(version)
    local  rp= {
		{"gambleType",CCInteger:create(atoi(self.betType))},
        {"version",CCInteger:create(atoi(version))},
	}
    utils.requestServer('gameGamble.data', rp, nil, function ( tbl )
        -- dump( tbl, 'gameGamble.data,,,' , 10)
        gNotifierCenter:trigger("MsgQuizBetMainData", tbl)
    end, true)
end

-- 竞猜
function QuizBetController:reqGameGambleBet(extP)
    local p = CCArray:create()
    for k, v in pairs(extP) do
        if v.choose ~= 0 and v.choose ~= -1 then
            local valueRet = CCDictionary:create()
            valueRet:setObject(CCInteger:create(v.choose), "choose")
            valueRet:setObject(CCString:create(tostring(v.gambleId)), "gambleId")
            p:addObject(valueRet)
        end
    end

    local rp = {
        {"gambleType",CCInteger:create(atoi(self.betType))},
        {"bets", p},
    }
    utils.requestServer('gameGamble.bet', rp, nil, function ( tbl )
        -- dump( tbl, 'gameGamble.bet,,,' , 10)
        if tbl.success == "1" then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
            gNotifierCenter:trigger("MsgQuizBetMainSucessBet", tbl)
        end
    end )
end

-- 排行榜
function QuizBetController:reqGameGambleRank()
    local  rp= {
		{"gambleType",CCInteger:create(atoi(self.betType))},
	}
    utils.requestServer('gameGamble.rank', rp, nil, function ( tbl )
        -- dump( tbl, 'gameGamble.rank,,,' , 10)
        gNotifierCenter:trigger("MsgQuizBetUpdateRankView", tbl)
    end )
end

-- 历史记录
function QuizBetController:reqGameGambleHistory()
    local  rp= {
		{"gambleType",CCInteger:create(atoi(self.betType))},
	}
    utils.requestServer('gameGamble.history', rp, nil, function ( tbl )
        -- dump( tbl, 'gameGamble.history,,,' , 10)
        gNotifierCenter:trigger("MsgQuizBetUpdateHistoryView", tbl)
    end )
end

function QuizBetController:getItemNumByBets(num)
	local config = self.betBenefitTbl
	num = math.min(#config, num)
	local getNum = config and atoi(config[num]) or 0
	return getNum
end

function QuizBetController:updateBetCell(cell, data, type, canbet)
    if data.left then
        local info = string.split(data.left, ";")
        if not table.isNilOrEmpty(info) then
            cell.ui.m_lblDes1:setString(getLang(info[1]))
            self:addInfoPic(cell.ui.m_nodePic1, info[2], atoi(data.choose), 1, true, cell.ui.m_nodeSelected1, cell.ui.m_spr9Mask1, cell.ui.m_sprBg1_1, cell.ui.m_sprBg1_2, canbet)
        end
    end

    if data.right then
        local info = string.split(data.right, ";")
        if not table.isNilOrEmpty(info) then
            cell.ui.m_lblDes2:setString(getLang(info[1]))
            self:addInfoPic(cell.ui.m_nodePic2, info[2], atoi(data.choose), 2, true, cell.ui.m_nodeSelected2, cell.ui.m_spr9Mask2, cell.ui.m_sprBg2_1, cell.ui.m_sprBg2_2, canbet)
        end
    end

    if data.team1 then
        local str = string.format("(#%s) %s", data.team1.serverId, data.team1.abbr)
        cell.ui.m_lblDes1:setString(str)
        self:addInfoPic(cell.ui.m_nodePic1, data.team1, atoi(data.choose), 1, false, cell.ui.m_nodeSelected1, cell.ui.m_spr9Mask1, cell.ui.m_sprBg1_1, cell.ui.m_sprBg1_2, canbet)
    end

    if data.team2 then
        local str = string.format("(#%s) %s", data.team2.serverId, data.team2.abbr)
        cell.ui.m_lblDes2:setString(str)
        self:addInfoPic(cell.ui.m_nodePic2, data.team2, atoi(data.choose), 2, false, cell.ui.m_nodeSelected2, cell.ui.m_spr9Mask2, cell.ui.m_sprBg2_1, cell.ui.m_sprBg2_2, canbet)
    end

    if data.questionLang then
        cell.ui.m_lblQuestion:setString(getLang(data.questionLang))
    else
        cell.ui.m_lblQuestion:setString("")
    end

    -- 历史数据
    if type == 2 then
        cell.ui.m_sprWin:setVisible(data.choose == data.result)
        cell.ui.m_sprLose1:setVisible(data.choose ~= data.result)
        cell.ui.m_sprLose2:setVisible(data.choose ~= data.result)
    end
end

function QuizBetController:addInfoPic(parent, picInfo, choose, index, isbanner, nodeSelected, maskSelected, sprSelected1, sprSelected2, canbet)
    local Utils = Drequire('game.formationTrain.utils.Utils')
    local size = cc.size(0, 0)
	if isbanner then
		if picInfo == nil or picInfo == "" then
            picInfo = "UN"
        end
        picInfo = picInfo .. ".png"
        local spr = CCLoadSprite:call("createSprite", picInfo)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 140, true)
        size = spr:getContentSize()
		parent:removeAllChildren()
		parent:addChild(spr)
	else
		local icon = picInfo.icon
		if icon == "" or icon == nil then
			icon = "Allance_flay"
		end
	
		icon = icon .. ".png"
		parent:removeAllChildren()
		local flag = AllianceFlagPar:call("create", icon)
		flag = tolua.cast(flag, "cc.Node")
		flag:setScale(140/flag:getContentSize().width)
        size = flag:getContentSize()
		parent:addChild(flag) 
	end

    nodeSelected:removeAllChildren()
    maskSelected:setVisible(false)
    sprSelected1:setVisible(false)
    sprSelected2:setVisible(false)
	if choose == -1 or choose == 0 then
		parent:setScale(1)
	else
		parent:setScale(choose == index and 1.2 or 0.9)
        sprSelected1:setVisible(choose == index)
        sprSelected2:setVisible(choose ~= index)
        -- maskSelected:setVisible(choose ~= index)
        maskSelected:setContentSize(size)
        if choose == index then
            local ani = Utils.createSpine( 'select_jc', 'animation' )
            if  ani then
                nodeSelected:setVisible(true)
                if not canbet then
                    ani:setTimeScale(0)
                end
                nodeSelected:addChild(ani)
            end
        end
	end
end

function QuizBetController:setItemIcon(spriteIcon, size)
    local pic = CCCommonUtilsForLua:getPropByIdGroup("goods", self.betItemId, "icon")
	local sf = utils.getSafeSpriteFrame(pic .. ".png", "blankFrame.png")
	spriteIcon:setSpriteFrame(sf)
	spriteIcon:setScale(size/spriteIcon:getContentSize().width)
end

return QuizBetController
