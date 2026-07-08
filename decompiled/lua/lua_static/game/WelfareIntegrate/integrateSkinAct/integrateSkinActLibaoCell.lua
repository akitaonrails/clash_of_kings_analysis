local superClass = Drequire("game.LiBao.LibaoCommonView_V1")
local integrateSkinActLibaoCell = class("integrateSkinActLibaoCell",superClass)

function integrateSkinActLibaoCell:create( param,uiIns,libaoList )
    self.m_init = true
    self.m_cellIndex = param.index
    return self:pre_create(param,uiIns,libaoList)
end

function integrateSkinActLibaoCell:getLibaoLeftTime(  )
    local et = self.m_et__
    if not et then
        et = self and require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance():getActEndTime() or 0
        self.m_et__ = et
    end
    return math.max(0,et - utils.timeNow() )
end

function integrateSkinActLibaoCell:setTableView(  )
    local exItems = nil
    self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.itemData, true)
    for k,v in pairs(self.m_itemListTbl) do 
        v.libaoId = self.libaoId
    end
    local listViewSize = self.m_infolistNode:getContentSize()
    listViewSize = cc.size(listViewSize.width, listViewSize.height - 20)
    
    if self.itemData.options then
        -- 存在组合礼包
        local tmpItemData =  self.itemData
        tmpItemData.libaoId = self.libaoId
        table.insert(self.m_itemListTbl, 1, {type = 100, itemData = tmpItemData})
    end

    local rewards = {}
    for _,v in ipairs(self.m_itemListTbl) do
        table.insert(rewards,{
            type = "7",
            value = {
                id = v.itemId,
                num = v.num
            },
            isBling = v.shine == 5 and true or nil
        })
    end

    table.reverse(rewards)
    local reward_node = self.m_reward_node__
    if reward_node then
        reward_node:removeFromParent(true)
        self.m_reward_node__ = nil
    end

    local ny = 150
    local ty = self.s_ty
    if not ty then
        local rec_top = require("game.WelfareIntegrate.integrateSkinAct.integrateSkinActMgr").getInstance():accessToplineWorldPosition()
        ty = rec_top and self:convertToNodeSpace(rec_top).y or 386
        self.s_ty = ty
    end
    ty = ty + self.m_uiIns._ui_offy or 0
    -- self.s_ty or utils.convertToNodeCoord(self,self.m_actViewIns__.ui.m_topLine).y
    -- self.s_ty = ty
    local th = math.max(100,ty - ny + 28)
    reward_node = utils.getExtendClass("multiRewardScroll",true):create(cc.size(640,th),rewards,{570,"icon_kuang.png",
    94,150,1,{cc.c3b(65, 183, 40),18}, 4 },4, 30 )

    reward_node:setPosition(cc.p(10,ny))
    self:addChild(reward_node)
    self.m_reward_node__ = reward_node

    self:setExItems(exItems)
    self.m_exItemBg:setVisible(not table.isNilOrEmpty(exItems))
end
function integrateSkinActLibaoCell:addTableViewBg(  ) end
function integrateSkinActLibaoCell:applyMidLocalization(  ) end
function integrateSkinActLibaoCell:onTouchBegan( x,y )
    local winsize = cc.Director:getInstance():getIFWinSize()
    if y > winsize.height - 630 then
        return false
    end
    return true
end

function integrateSkinActLibaoCell:onEnter(  )
    self.m_uiIns:getMoveCellEvent():add(self.onCellMove,self)
    local _ = superClass.onEnter and superClass.onEnter(self)
    
    self:onCellMove()
end

function integrateSkinActLibaoCell:onExit(  )
    self.m_uiIns:getMoveCellEvent():remove(self.onCellMove,self)
    local _ = superClass.onExit and superClass.onExit(self)
end

function integrateSkinActLibaoCell:onCellMove()
    if self.m_uiIns.m_tableView and self.m_touchLayer then
        local myIdx = self.m_param.index + 1
        local curShowIdx = self.m_uiIns.m_tableView.curShowCellIndex
        self.m_touchLayer:setTouchEnabled(myIdx == curShowIdx)
        self:showAvatar()
    end
end
function integrateSkinActLibaoCell:runRewardAction()
    self.m_reward_node__:setScaleY(0)
    self.m_reward_node__:stopAllActions()
    local action = cc.ScaleTo:create(0.2,1,1)
    self.m_reward_node__:runAction(action)
    self.m_down_nodeccb:setScaleY(0)
    self.m_down_nodeccb:stopAllActions()
   self.m_down_nodeccb:runAction( cc.ScaleTo:create(0.2,1,1))
end

function integrateSkinActLibaoCell:showAvatar()
    if self.m_init then
        self.m_init = false
        return
    end
    if not self.m_avatar_tbls then
        return
    end
    if #self.m_avatar_tbls > 0 then
        return
    end
    self:addAvatar(self.m_avatarData)
end

function integrateSkinActLibaoCell:setAvatar(itemData)
    self.m_avatarData = itemData
    self.m_avatar_tbls = {}
    if self.m_cellIndex ~= 0 then
        return
    end
    self:addAvatar(itemData)
end

function integrateSkinActLibaoCell:addAvatar(itemData)
    if itemData.para6 and itemData.para6 ~= "" then
        -- itemData.para6 = "face_sd_out,320,130,0.85|Wings_sd_face,320,130,0.85|Nameplate_10_face,420,230,0.5|march_santaclaus_face,0,0,0.5,520,330,13"
        local avatarTbl = string.split(itemData.para6, "|")
        -- dump(itemData.para6,"itemData.para6")
        for i, avatarInfo in pairs(avatarTbl) do
            if avatarInfo ~= "" then
                local tbl = string.split(avatarInfo, ",")
                if tbl[1] ~= "" then
                    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1],tbl)
                    self.m_titleSpr:addChild(avatarShow)
                    table.insert(self.m_avatar_tbls,{facenode=avatarShow,facetbl=tbl})
                    if tbl[2] then
                        avatarShow:setPositionX(tonumber(tbl[2]))
                    end
                    if tbl[3] then
                        avatarShow:setPositionY(tonumber(tbl[3]))
                    end
                    if tbl[4] then
                        avatarShow:setScale(tonumber(tbl[4]))
                    end
                end
            end
        end
    end
end

return integrateSkinActLibaoCell