-- @Author:fenghaibin 
-- @Date: 2021-03-23
-- @Description: 装扮宝箱 皮肤返场页面类

local TableViewSmoker = Drequire('Editor.TableViewSmoker')
local superClass = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinActNewView")
local libaoView = superClass.libaoView
local integrateSkinActReturnNewView = class('integrateSkinActReturnNewView', superClass)


function integrateSkinActReturnNewView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "Skin_act_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Skin_act_hall_face")
    
    local view = integrateSkinActReturnNewView.new()
    if GlobalDataCtr.isOpenCokPayment() then 
       
        local winSize =  GlobalDataCtr.getContentSizeByCokPayment(view)
        local path = "game.WelfareIntegrate.integrateSkinAct.integrateSkinActNewView_ui"
        local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")
       -- utils.getExtendClass( 'Template_ui' ):create(view,'integrateSkinActNewView1.ccbi',1,nil,true,{'onRateHelp',"onClickHall"})
    else 
        utils.getExtendClass( 'Template_ui' ):create(view,'integrateSkinActNewView1.ccbi',1,nil,true,{'onRateHelp',"onClickHall"})
    end 
 

 --  
    view:initView()
    return view
end 

function integrateSkinActReturnNewView:onGoodsBack( tbl )
    if not self.m_hadInitPreview then
        self.m_hadInitPreview = true
        local reward_info = {}
        for _,v in ipairs(tbl) do
            if v.m_info.isAvatar == "1" then
                local itemId = v:getBuyItemId()        
                local s_name,s_id = self:getStatusInfoByItemId(itemId, "effectart")
                if s_name == "" then
                    local tbl_frame = AvatarController:getInstance():findHeadFrameInfoByItemId(itemId)
                    local pic_name = nil
                    if tbl_frame then 
                        pic_name = tbl_frame.pic_name   --头像框没有effectart,有pic_name
                    end
                    s_name = pic_name

                    if not DynamicResourceController2:call("checkDynamicResource", s_name) then
                        s_name = nil
                    end
                end
                if not string.isNilOrEmpty(s_name) then
                    table.insert(reward_info,{
                        type = "7",
                        value = {
                            id = itemId,
                            num = '0'
                        },
                        s_name = s_name,
                        t_name = utils.getItemNameByItemId(itemId)
                    })
                end
            end
        end
        self.m_pre_reward_info = reward_info
        local ev = self:getTouchPreviewEv()
        local multi_node = utils.getMultiRewardNode(reward_info,{600,"icon_kuang.png",74,90,1,{cc.c3b(255, 255, 255),18},4 },ev)
        self.ui.m_switchRoot:addChild(multi_node)
        multi_node:setPosition(cc.p(-300,GlobalDataCtr.isOpenCokPayment()and -70 or  -120))
        multi_node:setVisible(self.m_curIdx == 1)
        self.m_preview_node = multi_node
    end
end

function integrateSkinActReturnNewView:onpreviewIconTouch(touchNode)
    if not touchNode then
        return
    end
    local inner = self.m_preview_node:getContainer()
    if not inner then
        return
    end
    local all_chs = inner:getChildren()
    if table.isNilOrEmpty(all_chs) then
        return
    end
    local pa = touchNode:getParent()
    if not pa then
        return
    end
    local find_idx = table.findVar(all_chs,pa)
    if not find_idx then
        return
    end
    self.m_nowpreviewIdx = find_idx
    local tblView = self.ui.m_libaoRoot:getChildren()[1].m_tableView
    tblView:moveNextCell(find_idx-1, true)
end
function integrateSkinActReturnNewView:onClickHall()
    local tblView = self.ui.m_libaoRoot:getChildren()[1].m_tableView
    local index =  tblView.curShowCellIndex
    local view = Drequire("game.WelfareIntegrate.integrateSkinAct.integrateSkinHall"):create(false,index)
    PopupViewController:addPopupView(view)
end
return integrateSkinActReturnNewView