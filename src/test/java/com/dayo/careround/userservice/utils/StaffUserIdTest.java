package com.dayo.careround.userservice.utils;

import com.dayo.careround.userservice.data.models.Doctor;
import com.dayo.careround.userservice.data.repositories.UserRepository;
import com.dayo.careround.userservice.services.DirectoryService;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.*;

/** userId is the internal id (JWT sub) that other services store for staff. */
class StaffUserIdTest {

    @Test
    void everyStaffResponseCarriesTheInternalIdAsUserId() {
        Doctor d = new Doctor();
        UUID id = UUID.randomUUID();
        d.setId(id);
        d.setPublicId(UUID.randomUUID());
        d.setFirstName("A");
        d.setLastName("B");
        assertThat(UserMapper.toUserResponse(d).userId()).isEqualTo(id);
        assertThat(UserMapper.toUserResponse(d).publicId()).isNotEqualTo(id);

        UserRepository users = mock(UserRepository.class);
        when(users.findAllById(List.of(id))).thenReturn(List.of(d));
        assertThat(new DirectoryService(users).byIds(List.of(id)).get(0).userId()).isEqualTo(id);
    }
}
