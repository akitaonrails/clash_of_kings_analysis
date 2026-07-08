--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-06 17:43:10

local PosterView = class("PosterView",cc.Layer)
local PosterCell = Drequire("game.blog.PosterPageCell")
local OFFSET_X = 60 --页签小原点的间隔距离
local voteType = {
    Bad = 0,
    Good = 1,
    WTF = 2,
}

function PosterView:create(viewSize)
    local view = PosterView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PosterView.ccbi",0,viewSize,true,
    {"onClickShareBtn","onClickTipBtn","onClickGoodBtn","onClickBadBtn","onClickWTFBtn"})
    if view:initView(viewSize) then
        return view
    end
end

function PosterView:initView(viewSize)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        local oldSize = self.ui.m_listNode:getContentSize()
		self.ui.m_listNode:setContentSize(cc.size(oldSize.width, oldSize.height - Cocos_iPhoneXBottomSpace))
        self.ui.m_downNode:setPositionY(self.ui.m_downNode:getPositionY() + Cocos_iPhoneXBottomSpace) 
    end
    self.controller = require("game.blog.PosterViewController"):getInstance()
    self.controller:reqShareState()
    self.m_data = self.controller:checkAndGetData()
    self.ui.m_shadeLayer:setVisible(false)
    self:addPageView()
    return true
end

function PosterView:onEnter( )
    registerScriptObserver(self,self.refreshView,"msg.posterView.update")
    registerScriptObserver(self,self.onGetRewardDetailBack,"MSG_GET_REWARD_DETAIL_BACK")
end

function PosterView:onExit( )
    unregisterScriptObserver(self,"msg.posterView.update")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function PosterView:addPageView( )
    self.m_curIdx = 1
    local listSize = self.ui.m_listNode:getContentSize()
    local function createFunc(index)
		if index >= 0 and index < #self.m_data then
        	return PosterCell:create(self.m_data[index+1],listSize)
        end
    end

    local function refreshFunc(cell, index)
        cell:setData(self.m_data[index+1])
    end

    local function cellMoveEvent(cell, index)
	    self.m_curIdx = index + 1
        self:refreshView()  
    end

    --TableViewPage 
    self.m_tableViewList = require("game.utility.TableViewCircle").new({
    	size = listSize,--cc.size(900,listSize.height),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.m_data,
        cellSize    = listSize,--cc.size(900,listSize.height),
    })
    self.ui.m_listNode:addChild(self.m_tableViewList)

    --yebiao
    self.ui.m_lineNode:removeAllChildren() 
    local position_x = 0    
    OFFSET_X = #self.m_data > 8 and 35 or OFFSET_X
    for k,v in ipairs(self.m_data) do
        local spr_bg = CCLoadSprite:createSprite("icon_new_yebiao01.png")
        spr_bg:setPosition(ccp(position_x,0))
        spr_bg:setTag(k)
        self.ui.m_lineNode:addChild(spr_bg)        
        position_x = position_x + OFFSET_X
    end
    self.select_spr = CCLoadSprite:createSprite("icon_new_yebiao02.png")
    self.select_spr:setPosition(ccp(0,0))        
    self.select_spr:setVisible(true)
    self.ui.m_lineNode:addChild(self.select_spr)
    self.ui.m_lineNode:setPositionX(self.ui.m_lineNode:getPositionX() - OFFSET_X/2 * (#self.m_data - 1))
end

function PosterView:refreshView( )
    local spr_bg = self.ui.m_lineNode:getChildByTag(self.m_curIdx)
    if spr_bg then
        self.select_spr:setPosition(spr_bg:getPosition())
    end
    self.ui.m_rewardNode:removeAllChildren()
    local rewardId = self.controller:getRewardIdById(self.m_data[self.m_curIdx].id)    
    if rewardId and rewardId ~= "" then
        local listReward = Drequire("game.CommonPopup.RewardTblView"):create(rewardId,5)
        listReward:setCellBGVisible(false)
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardData = arrayToLuaTable(reward)
        local rewardNum = #rewardData > 0 and #rewardData or 5
        listReward:setPositionX(-85*rewardNum/2 - 50)
        listReward:setPositionY(-40)        
        self.ui.m_rewardNode:addChild(listReward)
        self.ui.m_shareNode:setVisible(true)
        self.ui.m_shareNode:setPositionX(320 + 85*rewardNum/2 + 30)
    else
        self.ui.m_shareNode:setVisible(false)
    end    
    if self.controller:getPosterStateById(self.m_data[self.m_curIdx].id) then
        self.ui.m_shadeLayer:setVisible(true)
        self.ui.m_tipLabel:setString(getLang("9700329"))
    else
        self.ui.m_shadeLayer:setVisible(false)
        self.ui.m_tipLabel:setString("")               
    end

    local isVoted = self.controller:getVoteStateById(self.m_data[self.m_curIdx].id)
    self.ui.m_voteNode:setVisible(not isVoted)

    local showDesc = not string.isNilOrEmpty(self.m_data[self.m_curIdx].desc)
    self.ui.m_tipBtn:setVisible(showDesc)    
end

--点击分享按钮
function PosterView:onClickShareBtn( )
    -- self.ui.m_shareBtn:setEnabled(false)
    local posterId = self.m_data[self.m_curIdx].id
    local function callback(tblData)
        -- self.ui.m_shareBtn:setEnabled(true)
        local shareType = -1    --无效值 
        local shareResult = -1  --无效值 shareResult: 成功1 失败2 取消3
        if tblData then 
            shareType = tblData.shareType
            shareResult = tblData.shareResult
        end
        if shareResult == 1 then 
            self.controller:reqShareReward(posterId)
        else
        end
    end
    local shareId = self.m_data[self.m_curIdx].share_id
    local shareParam = {
        shareType=1, 
        shareId=shareId, 
        shareLink="", 
        callback=callback, 
        shareTag="POSTERVIEW_SHARE_SUCCESS",        
    }
    local function openShareView()
        local view = Drequire("game.CommonPopup.CommonShareView"):createEx(shareParam)
        if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)	
		else
			callback({shareResult=1,shareType=-1})
		end
    end

    --如果存在分享的图片，则走图片分享模式
    local frame = CCLoadSprite:call("getSF", posterId.."_share.png")
    if frame then           
        shareParam.shareType = 3
        local function savePic( )
            local path = self:saveSharePic(posterId.."_share.png",frame)
            shareParam.shareLink = path
        end
    
        local callFunc1 = cc.CallFunc:create(savePic)
        local callFunc2 = cc.CallFunc:create(openShareView)
        local delay = cc.DelayTime:create(0.25)
        local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
        self:runAction(seq)
    else
        openShareView()
    end

end

--分享按钮和奖励居中显示
function PosterView:onGetRewardDetailBack(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end
    local localId = self.controller:getRewardIdById(self.m_data[self.m_curIdx].id)    
    if localId and rewardId == localId then
        self.ui.m_rewardNode:removeAllChildren()
        local listReward = Drequire("game.CommonPopup.RewardTblView"):create(rewardId,5)
        listReward:setCellBGVisible(false)
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardData = arrayToLuaTable(reward)
        local rewardNum = #rewardData > 0 and #rewardData or 5
        listReward:setPositionX(-85*rewardNum/2 - 50)
        listReward:setPositionY(-40)
        self.ui.m_rewardNode:addChild(listReward)
        self.ui.m_shareNode:setPositionX(320 + 85*rewardNum/2 + 30)
    end
end

function PosterView:saveSharePic(name,frame)
    local picNode = cc.Sprite:createWithSpriteFrame(frame)
    picNode:setAnchorPoint(ccp(0,0))    
    picNode:setTag(10)
    self:addChild(picNode)
    local size = picNode:getContentSize()
    local texture = cc.RenderTexture:create(size.width, size.height)

	texture:beginWithClear(0, 0, 0, 1.0)
	picNode:visit()
	texture:endToLua()
	local m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. name
    texture:saveToFile(name,false)
    self:removeChildByTag(10)
    return m_picPath
end

function PosterView:onClickTipBtn( )
    local dialog = self.m_data[self.m_curIdx].desc    
    local view = Drequire("commonView.commonTipsView"):create({
        text = getLang(dialog),
    })
    PopupViewController:call("addPopupView", view)
end

--投票点赞
function PosterView:onClickGoodBtn()
    local id = self.m_data[self.m_curIdx].id
    if not self.controller:getVoteStateById(id) then
        self.controller:votePosterById(id,voteType.Good)
    end
end

function PosterView:onClickBadBtn()
	local id = self.m_data[self.m_curIdx].id
    if not self.controller:getVoteStateById(id) then
        self.controller:votePosterById(id,voteType.Bad)
    end
end

function PosterView:onClickWTFBtn( )
    local id = self.m_data[self.m_curIdx].id
    if not self.controller:getVoteStateById(id) then
        self.controller:votePosterById(id,voteType.WTF)
    end
end

return PosterView