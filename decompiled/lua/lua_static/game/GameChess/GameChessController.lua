--对战棋 控制类
local GameChessController = class("GameChessController")


local _GameChessInstance = nil

function GameChessController.getInstance()
    if  _GameChessInstance == nil then
        _GameChessInstance = GameChessController.new()
    end

    return _GameChessInstance
end

function GameChessController:ctor()
   self.actId = "57621"
   --战斗
   self.fightPlayerData = {}
   self.fightActionData = {}
   self.fightChessData = {}
   self.chessPieceXml ={}
   self.chessSkillXml = {}
   --第几局
   self.round = 0
   --我，对方 胜利场次 
   self.fightPlayerWinCount = {0,0} 

    --皮肤 和 商店 
   self.curSkinId = "0"
   self.skinData = {}
   self.storeData = {}
   self.storeIds = {}
   self:initConfig()
 
end
function GameChessController:resetData()
    self.round = 0
    self.fightPlayerWinCount = {0,0} 
  
end
function GameChessController:initConfig()
  
    --棋子表
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("game_chess")
    for k,v in pairs(_xmlData or {}) do
       --local config = {chessType = tonumber(v.chessType),icon = v.icon,maxAttack = v.maxAttack,blood = v.blood,ad = v.ad}
       v.chessType = tonumber(v.chessType)
       self.chessPieceXml[v.chessType] = v
    end
   --技能表
    local _skillXmlData = CCCommonUtilsForLua:getGroupByKey("game_chess_skill")
    for k,v in pairs(_skillXmlData or {}) do
        --local config = {id = v.id,name = v.name,icon = v.icon,desc = v.desc,flyFlag = v.flyFlag,hurtIcon = v.hurtIcon,effect = v.effect,}
        self.chessSkillXml[v.id] = v
     end
    
    --皮肤表
    local _skinXmlData = CCCommonUtilsForLua:getGroupByKey("game_chess_skin")
    for k,v in pairs(_skinXmlData or {}) do
        --id,name,chessBg,chessChooseBg,bgMy,bgEnemy,headK,lockNum,isUnlock,centerIconR,centerIconR_g
        v.isUnlock = v.lockNum == "0"
        local id = v.id
        self.skinData[id] = v
    end
end

--比赛是否结束 三局两胜
function GameChessController:isGameEnd()
      for i,v in ipairs(self.fightPlayerWinCount) do
          if v == 2 then
              return true
          end
      end
      return false
end

--开始界面信息
function GameChessController:reqData()
    utils.requestServer( 'chess.data', 
            {}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function GameChessController:parseData(tbl)
   -- dump(tbl,"GameChessController:parseData------",10)

    ------开始界面信息
    if tbl.chessLevel then
        self.level = tbl.chessLevel
    end
    if tbl.chessMaxExp then
        self.allExp = tonumber(tbl.chessMaxExp)
    end
    if tbl.chessExp then
        self.curExp = tonumber(tbl.chessExp)
    end
    --皮肤
    if tbl.useSkin then
        self.curSkinId = tbl.useSkin
    end
    if tbl.skins then
        for i,v in ipairs (tbl.skins) do
            if self.skinData[v] then
                self.skinData[v].isUnlock = true
            end
        end
    end
    --商城 代币数量
    if tbl.chessGold then
        self.storeCoin = tonumber(tbl.chessGold)
    end
   

    
    CCSafeNotificationCenter:postNotification("GameChessStart_refresh")
end


--请求匹配
function GameChessController:reqMatching(successCallBack)
    utils.requestServer( 'chess.join.game', 
    {}, nil, function ( tbl )
          if successCallBack then
             successCallBack()
          end
            
    end ,nil)
end
--取消匹配
function GameChessController:reqCancelMatching(successCallBack)
    utils.requestServer( 'chess.cancel.game', 
    {}, nil, function ( tbl )
         if successCallBack then
            successCallBack()
         end
    end ,nil)
end
--请求离开
function GameChessController:reqQuit()
   utils.requestServer( 'chess.exit', 
    {}, nil, function ( tbl )
        
    end ,nil)
end
--请求准备战斗
function GameChessController:reqWait(successCallBack)
    utils.requestServer( 'chess.init.game', 
    {}, nil, function ( tbl )
        if successCallBack then
            successCallBack()
         end
    end ,nil)
end

--出阵
function GameChessController:reqStartGame(chessTbl)
    local retArr = CCArray:create()   
    for i,v in ipairs(chessTbl) do
        retArr:addObject(CCInteger:create(v))
    end
   
    utils.requestServer( 'chess.start.game', 
    {{"chess",retArr}}, nil, function ( tbl )
        
    end ,nil)
end
--推送匹配成功
function GameChessController:pushMatchingResult(tbl)
    local json = require("CommonLib.dkjson")
	local jsonData = json.decode(tbl.data)	
    if jsonData.optType then
        --匹配失败
        --optType	1主动取消 2超时取消 3服务器维护
        local dialogId = {"52045224","52045160","52045223"}
        local text = dialogId[tonumber(jsonData.optType )]
        YesNoDialog:show(getLang(text), nil)
        return
    end
    self.fightPlayerData = {}
    local myUid = PlayerInfoController:getUid()
    local index  =  myUid == jsonData.player1.uid and 1 or 2
    self.fightPlayerData[index] = jsonData.player1
    index  =  myUid == jsonData.player2.uid and 1 or 2
    self.fightPlayerData[index] = jsonData.player2
    CCSafeNotificationCenter:postNotification("GameChessStart_refresh", CCString:create(""))
    local view = Drequire("game.GameChess.GameChessPlayerInfoView"):create(jsonData)
    PopupViewController:addPopupView(view)
end
--推送输赢结果
function GameChessController:pushFightWin(tbl)
    dump( tbl,"game-----pushFightWin--------")
    --type  1掉线，2中途主动退出 3正常比赛输赢，动画播放之后弹结果 4服务器维护，
    if tbl.win and  tbl.type ~= "3" then
        --弹出输赢界面
        CCSafeNotificationCenter:postNotification("GameChess_gameEnd")
        local dialog = tbl.win == "1" and "52045215" or "52045218"
        dialog = tbl.type == "4" and "52045223" or dialog
        YesNoDialog:show(getLang(dialog), function ()
             self:reqData()
             CCSafeNotificationCenter:postNotification("GameChess_gameEnd",CCString:create("CLOSE_UI"))
        end)
    end
end
--推送战斗结果
function GameChessController:pushFightResult(tbl)
    self.fightChessData = {}
    self.fightActionData = {}
    local json = require("CommonLib.dkjson")
	local data = json.decode(tbl.data)	
    local jsonData = json.decode(data.report)
  
    local function parsefightChessData(data,uid)
        if not table.isNilOrEmpty(data) then
            for i,v in ipairs(data) do
                if not self.fightChessData[v.chessId] then
                    v.posIndex =  PlayerInfoController:getUid()	 == uid and 1 or 2
                    self.fightChessData[v.chessId] = v
                end
            end
        end
    end
    if jsonData.player1 then
     
        parsefightChessData(jsonData.player1.chss,jsonData.player1.uid)
    end
    if jsonData.player2 then
      
        parsefightChessData(jsonData.player2.chss,jsonData.player2.uid)
    end
    if jsonData.win then
        --服务器的赢是哪一方
        local win = tonumber(jsonData.win)
        --服务器的哪一方
        local myAB =  self.fightPlayerData[1].playerAB
        --客户端解析我方index是1 对方是2
        local index = win == myAB and 1 or 2
        self.fightPlayerWinCount[index] = self.fightPlayerWinCount[index] + 1
    end
    if jsonData.firstAtk then
        --服务器的哪一方
        local myAB =  self.fightPlayerData[1].playerAB
        local firstAtk = tonumber(jsonData.firstAtk)
        self.firstAtk = myAB == firstAtk
    end
  
    if not table.isNilOrEmpty(jsonData.rounds) then
        for i,v in ipairs(jsonData.rounds) do
            for j,action in ipairs(v.fightActions) do
                table.insert(self.fightActionData,action)
            end
        end
    end
    
 
    CCSafeNotificationCenter:postNotification("GameChess_palyFight")
end

--商店皮肤界面
--商店界面
function GameChessController:reqShopData()
    utils.requestServer( 'chess.shop', 
    {}, nil, function ( tbl )
        self:parseShopData(tbl)
       
    end ,nil)
end
function GameChessController:parseShopData(tbl)
    local index = 0
    self.storeItemIds = {}
    if tbl.shops then
        local index = 0
       for i,v in ipairs(tbl.shops) do
           index = math.floor((i-1) / 2) + 1
           local config = { type = 0,itemId = v.itemId, num = v.minNum,nowBuyNum = tonumber(v.num) ,price = tonumber(v.price) or 10,maxNum = tonumber(v.maxNum)}
           if not  self.storeItemIds[index] then
               self.storeItemIds[index] = {}
            end
            table.insert(self.storeItemIds[index],v.itemId)
            self.storeData[v.itemId] = config
       end
       CCSafeNotificationCenter:postNotification("GameChess_buy")
    end

end
function GameChessController:reqBuy(itemId,num)
    utils.requestServer( 'chess.shop.buy', 
    {{"item",CCString:create(itemId)},{"num",CCInteger:create(num)}}, nil, function ( tbl )
        if tbl.chessGold then
            self.storeCoin = tonumber(tbl.chessGold)
        end
        --更新已购买数量
        if self.storeData[itemId] then
            self.storeData[itemId].nowBuyNum =  self.storeData[itemId].nowBuyNum + num
        end
        --提示购买成功
        LuaController:flyHint("", "", getLang("101093")) 
        CCSafeNotificationCenter:postNotification("GameChess_buy")
       
    end ,nil)
end
-- 更换皮肤
function GameChessController:reqChangeSkin(skinId,callback)
    local skinId1 = tonumber(skinId)
    utils.requestServer( 'chess.skin', 
    {{"skinId",CCInteger:create(skinId1)}}, nil, function ( tbl )
      
      self.curSkinId = skinId
      self.skinData[skinId].isUnlock = true
      if callback then
         callback()
      end
        --提示切换成功
        LuaController:flyHint("", "", getLang("105276")) 
    end ,nil)

end


------------------------------------------

--活动是否开启
function GameChessController:isOpen()
    if isCrossServerNow() then return false end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("chess_pvp") == false then return false end

    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        self.startTime = startTime
        self.endTime = endTime
        if startTime < now and now < endTime then
            return true
        end
    end
    return true
end


----主UI ICON----

function GameChessController:showPopView()
    if not self:isOpen() then return end
   
    local view = Drequire("game.GameChess.GameChessStartView"):create()
    PopupViewController:addPopupInView(view)
end

function GameChessController:checkIcon()
    if CCCommonUtilsForLua:isFunOpenByKey("chess_Expressway") == false then
        return
    end
    if self:isOpen() then
     self:tryCreateIcon()
    end
 end
 
 function GameChessController:getIconConfig()
     return {iconName = "game.GameChess.GameChessIcon", iconType = 6, order = 2}
 end
 function GameChessController:tryCreateIcon()
     UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
 end
 
 function GameChessController:tryDestroyIcon()
     UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
 end
 

return GameChessController
