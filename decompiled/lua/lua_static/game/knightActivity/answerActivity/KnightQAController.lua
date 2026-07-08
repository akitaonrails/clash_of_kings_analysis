--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-28 19:01:38
--答题cmd


local superClass = Drequire("game.knightActivity.KnightActControllerTemplate")
local KnightQAController = class("KnightQAController",superClass)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local __instance = nil
function KnightQAController:getInstance( )
    if __instance == nil then
        __instance = KnightQAController.new()
    end
    return __instance
end

function KnightQAController:purge( )
    self.super:purge()
    __instance = nil
end

--打开答题活动界面
function KnightQAController:openMainView( )
    local view = Drequire("game.knightActivity.answerActivity.KnightQAView"):create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end

--看广告加答题次数
function KnightQAController:reqPanelBaseDataByAd(adType)    
    if -1 ~= self:getObjType() and -1 ~= self:getObjIndex() then
        local stage = require("game.knightActivity.KnightActivityController"):getInstance():getStage()
        local index = self:getObjIndex()
        utils.requestServer(KnightActConstData.COMMAND.openPanel, 
            {
                {"stage",CCInteger:create(stage)},
                {"index",CCInteger:create(index)},
                {"videoType",CCInteger:create(adType)}
            }, nil, 
        function(data)
            self:parseScoreData(data)            
            self:parsePanelData(data)         
            --处理完成通知刷新
            LuaController:flyHint("", "", getLang("682812"))

            if adType and data.panelInfo and data.panelInfo.ad then
                require("game.controller.LuaAdController").getInstance():setData(data.panelInfo.ad)
            end

            CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updatePanelData)
        end)
    end
end

--解析积分界面数据
function KnightQAController:parsePanelData(data)
    --dump(data,"KnightQAController:parsePanelData-----",10)
    if data.panelInfo then
        data = data.panelInfo
    end
    self.rightAnswer = data.isRight and {isRight = data.isRight ,index = data.infoDic.answer} or nil
 
    self.rightCount = data.rightCount or 0
   
   if not  self.data then
      self.data = {}
   end
    if data.refresh then
       data =  data.refresh
        
    end
    self.score = data.score or 0
    if data.joinTime then
        self.data.joinTime = tonumber(data.joinTime)
    end
    if data.joinLimit then
        self.data.joinLimit = tonumber(data.joinLimit)
    end
    if data.isOpening then
        self.data.isOpening = data.isOpening == "1"
    end
    if data.questionId then
        self.data.questionId = data.questionId 
       
    end
    if data.questionIndex then
        self.data.index = data.isOpening == "1" and tonumber(data.questionIndex) or -1
        
     end

    if data.overTime then
        self.data.overTime = math.ceil(tonumber(data.overTime))/1000
    end
    if data.totalSize then
        self.data.totalSize = tonumber(data.totalSize)
    end
   
    CCSafeNotificationCenter:postNotification("FestivalActKnightQAView_refresh")
 
    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updatePanelData)
  
    
end
function KnightQAController:reqAnswer( index,answer )
    -- body
    utils.requestServer( 'knightArena.answer', 
    {{"index",CCInteger:create(index)},{"answer",CCInteger:create(answer)}}, nil, function ( tbl )
    
      self:parsePanelData(tbl)
      end )
   
end

function KnightQAController:reqStart()
    utils.requestServer( 'knightArena.startGuessing', 
          nil, nil, function ( tbl )
          self:parsePanelData(tbl)
         
      end )
end


--返回积分面板节点
function KnightQAController:getScoreViewNode(viewSize)
    local node = Drequire("game.knightActivity.answerActivity.KnightQAScoreNode"):create(self,viewSize)
    return node
end

return KnightQAController
