--@Description: 简洁战报图片分享
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-14 11:16:09

local MailBattleReport2PNG = class("MailBattleReport2PNG")
--子节点标签
local LAYER_TAG = {
	SUMMARY = 1,
	EXTRA = 2,
	ATTRBUTE = 3,
	DETAIL = 4
}
local TEXYTURE_MAX_HEIGHT= 4096

function MailBattleReport2PNG:createPNGByNode(_node, height, createTime)
    if _node == nil then
        return
    end   
    local originHeight = height
    height = math.min(TEXYTURE_MAX_HEIGHT-10,height) 
    local offset_y = originHeight-height
    local function callback(tblData)
        local shareType = -1    --无效值 
        local shareResult = -1  --无效值 shareResult: 成功1 失败2 取消3
        if tblData then 
            shareType = tblData.shareType
            shareResult = tblData.shareResult
        end

        if shareResult ~= 1 then 
        end       
    end

    local _child = _node:getChildByTag(25)
    local old_y = _child:getPositionY()
    --添加时间标题
    if _child and _child:getChildByTag(LAYER_TAG.SUMMARY) then
        _child:getChildByTag(1):setTimeVisible(true)
        _child:setPositionY(old_y-100-offset_y)
    end

    if originHeight > TEXYTURE_MAX_HEIGHT then
        _child:setAttributeNodeVisible(false)
    end

    local nodeSize = cc.size(640,height)   

    local texture = cc.RenderTexture:create(nodeSize.width,nodeSize.height,2,21)
    texture:beginWithClear(207/255, 193/255, 160/255, 1)
    _node:visit()
    texture:endToLua()
   
    _child:getChildByTag(1):setTimeVisible(false)
    _child:setPositionY(old_y)

    if originHeight > TEXYTURE_MAX_HEIGHT then
        _child:setAttributeNodeVisible(true)
    end

    local str = CCCommonUtilsForLua:call("timeStampToDate", createTime)
    local fileName = table.concat( {"mailBattle",str,"_record",".png"})
    self.m_picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName
    
    local function savePic( )        
        texture:saveToFile(fileName,false)
    end    
    local function openShareView()       
        local view = Drequire("game.CommonPopup.CommonShareView"):create(3, "", self.m_picPath, callback, "MailBattleReport2PNGShare")
        if view and view:hasAnyShareChannel() then
            PopupViewController:addPopupView(view)	
        else
            callback({shareResult=1})
        end
    end
    local callFunc1 = cc.CallFunc:create(savePic)
    local callFunc2 = cc.CallFunc:create(openShareView)
    local delay = cc.DelayTime:create(0.2)
    local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
    _node:runAction(seq) 
end

return MailBattleReport2PNG