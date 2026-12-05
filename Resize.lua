local _,A=...
function A.SetWindowMinimum(f,height,key)
    if key then f.resizeKey=key end
    f.minimumHeight=height
    local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
    local maximum=math.max(height,UIParent:GetHeight()/scale)
    f:SetResizeBounds(f:GetWidth(),height,f:GetWidth(),maximum)
    local saved=A.db.windowHeights[f.resizeKey]
    local target=math.min(maximum,math.max(height,type(saved)=='number' and saved or height))
    if not f.resizing and f:GetHeight()~=target then f:SetHeight(target) end
end
function A.StopResize(f)
    if not f.resizing then return end
    f:StopMovingOrSizing(); f.resizing=nil
    f.resizeGrip:SetScript('OnUpdate',nil)
    A.db.windowHeights[f.resizeKey]=f:GetHeight()
end
function A.EnableVerticalResize(f,height,key)
    f:SetResizable(true)
    local grip=CreateFrame('Frame',nil,f)
    f.resizeGrip=grip
    grip:SetPoint('BOTTOMLEFT',0,0); grip:SetPoint('BOTTOMRIGHT',0,0); grip:SetHeight(10)
    grip:SetFrameLevel(f:GetFrameLevel()+5)
    A.BlockMouseThrough(grip)
    local mark=grip:CreateTexture(nil,'OVERLAY')
    grip.mark=mark
    mark:SetTexture('Interface\\Buttons\\WHITE8X8'); mark:SetHeight(2)
    mark:SetPoint('BOTTOMLEFT',0,0); mark:SetPoint('BOTTOMRIGHT',0,0)
    mark:SetVertexColor(1,.82,0,1); mark:Hide()
    grip:SetScript('OnEnter',function() mark:Show() end)
    grip:SetScript('OnLeave',function() mark:Hide() end)
    grip:SetScript('OnMouseDown',function(_,button)
        if button~='LeftButton' or InCombatLockdown() or f.dragging then return end
        A.SetWindowMinimum(f,f.minimumHeight)
        f:StartSizing('BOTTOM'); f.resizing=true
        grip:SetScript('OnUpdate',function()
            if InCombatLockdown() or not IsMouseButtonDown('LeftButton') then A.StopResize(f) end
        end)
    end)
    grip:SetScript('OnMouseUp',function() A.StopResize(f) end)
    grip:SetScript('OnHide',function() mark:Hide(); A.StopResize(f) end)
    A.SetWindowMinimum(f,height,key)
end
